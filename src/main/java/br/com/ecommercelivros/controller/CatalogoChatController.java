package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.*;
import jakarta.servlet.http.HttpSession;
import java.util.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

// Chat embutido: visitante conversa sem cadastro; personalização e feedback persistido exigem sua própria identidade.
@RestController
@RequestMapping("/catalogo-chat")
public class CatalogoChatController {
    private final AcessoClienteChat acesso;
    private final ChatbotDadosService dados;
    private final ChatbotService chat;
    private final GeradorRespostaChat gerador;
    public CatalogoChatController(AcessoClienteChat acesso,ChatbotDadosService dados,ChatbotService chat,GeradorRespostaChat gerador){
        this.acesso=acesso;this.dados=dados;this.chat=chat;this.gerador=gerador;
    }
    public record Pergunta(String pergunta){}
    public record Avaliacao(Long mensagemId,boolean util,String correcao){}
    public record Mensagem(Long id,String pergunta,String resposta,String modelo){}
    private String token(HttpSession s){synchronized(s){
        if(s.getAttribute("catalogoChatCsrf")==null)s.setAttribute("catalogoChatCsrf",UUID.randomUUID().toString());
        return s.getAttribute("catalogoChatCsrf").toString();
    }}
    private void verificar(HttpSession s,String recebido){
        Object esperado=s.getAttribute("catalogoChatCsrf");
        if(esperado==null||recebido==null||!MessageDigest.isEqual(esperado.toString().getBytes(StandardCharsets.UTF_8),recebido.getBytes(StandardCharsets.UTF_8)))
            throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Reabra o assistente e tente novamente.");
    }
    @GetMapping public Map<String,Object> estado(HttpSession s){
        Long id=acesso.id(s);
        return Map.of("csrf",token(s),"autenticado",id!=null,"nome",id==null?"Visitante":dados.pagina(id).nome());
    }
    @PostMapping("/mensagem") public Mensagem mensagem(@RequestHeader(value="X-Chat-CSRF",required=false)String csrf,@RequestBody Pergunta pedido,HttpSession s){
        verificar(s,csrf);
        String texto=pedido.pergunta()==null?"":pedido.pergunta().trim();
        if(texto.isEmpty()||texto.length()>2000)throw new IllegalArgumentException("Escreva uma pergunta de até 2.000 caracteres.");
        Long id=acesso.id(s);
        if(id!=null){
            // Retorna a mensagem desta chamada, sem confundir respostas concorrentes em outras abas.
            var m=chat.responder(id,texto);
            return new Mensagem(m.getId(),m.getPergunta(),m.getResposta(),m.getModelo());
        }
        // Histórico anônimo limitado à sessão: não cria clientes fictícios nem contamina a massa de treinamento.
        // A mesma verificação de escopo da IA é aplicada ao visitante e ao cliente autenticado.
        var contexto=dados.contextoVisitante();
        @SuppressWarnings("unchecked")
        var anteriores=(List<GeradorRespostaChat.Turno>)s.getAttribute("catalogoChatVisitante");
        var resposta=gerador.gerar(contexto,anteriores==null?List.of():List.copyOf(anteriores),texto);
        var novos=new ArrayList<GeradorRespostaChat.Turno>(anteriores==null?List.of():anteriores);
        novos.add(new GeradorRespostaChat.Turno(texto,resposta.texto()));
        s.setAttribute("catalogoChatVisitante",List.copyOf(novos.subList(Math.max(0,novos.size()-3),novos.size())));
        return new Mensagem(null,texto,resposta.texto(),resposta.modelo());
    }
    @PostMapping("/feedback") public Map<String,String> feedback(@RequestHeader(value="X-Chat-CSRF",required=false)String csrf,@RequestBody Avaliacao pedido,HttpSession s){
        verificar(s,csrf);Long id=acesso.id(s);
        if(id==null)throw new ResponseStatusException(HttpStatus.UNAUTHORIZED,"Entre para registrar sua avaliação.");
        dados.avaliar(id,pedido.mensagemId(),pedido.util(),pedido.correcao());
        return Map.of("mensagem","Avaliação registrada. Obrigado!");
    }
    @ExceptionHandler({IllegalArgumentException.class,IllegalStateException.class})
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Map<String,String> erro(RuntimeException e){return Map.of("mensagem",e.getMessage());}
}
