package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.repository.CarrinhoCompraRepository;
import br.com.ecommercelivros.service.*;
import jakarta.servlet.http.HttpSession;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.*;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

// RNF0044: usa cliente autenticado no servidor; não aceita clienteId nos formulários.
@Controller
public class ChatbotController {
    private final CarrinhoCompraRepository carrinhos;
    private final ChatbotDadosService dados;
    private final ChatbotService chatbot;
    private final AcessoClienteChat acessoCliente;
    public ChatbotController(CarrinhoCompraRepository carrinhos,ChatbotDadosService dados,ChatbotService chatbot,AcessoClienteChat acessoCliente) {
        this.carrinhos=carrinhos;this.dados=dados;this.chatbot=chatbot;this.acessoCliente=acessoCliente;
    }
    private Long cliente(HttpSession session) {
        // RNF0044: identidade vem do login; o seletor do carrinho não troca o dono do chat.
        Long id=acessoCliente.id(session);
        if(id==null) throw new IllegalArgumentException("Entre como cliente para usar o chatbot.");
        return id;
    }
    private String token(HttpSession session) {
        synchronized(session) {
            var existente=session.getAttribute("chatbotCsrf");
            if(existente!=null) return existente.toString();
            String token=UUID.randomUUID().toString();session.setAttribute("chatbotCsrf",token);return token;
        }
    }
    private void verificar(HttpSession session,String recebido) {
        var esperado=session.getAttribute("chatbotCsrf");
        if(esperado==null || recebido==null || !MessageDigest.isEqual(esperado.toString().getBytes(StandardCharsets.UTF_8),recebido.getBytes(StandardCharsets.UTF_8)))
            throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Abra o chatbot novamente antes de enviar o formulário.");
    }
    @GetMapping("/chatbot")
    public String pagina(HttpSession session,Model model) {
        Long clienteId=cliente(session);
        model.addAttribute("chat",dados.pagina(clienteId));model.addAttribute("chatbotCsrf",token(session));return "chatbot";
    }
    @PostMapping("/chatbot/preferencias")
    public String preferencias(@RequestParam(defaultValue="") String _csrf,@RequestParam(required=false) List<String> categorias,
            @RequestParam(defaultValue="") String interesses,HttpSession session,RedirectAttributes flash) {
        verificar(session,_csrf);dados.salvarPreferencias(cliente(session),categorias,interesses);
        flash.addFlashAttribute("sucesso","Preferências salvas.");return "redirect:/chatbot";
    }
    @PostMapping("/chatbot/mensagem")
    public String mensagem(@RequestParam(defaultValue="") String _csrf,@RequestParam(defaultValue="") String pergunta,
            HttpSession session,RedirectAttributes flash) {
        verificar(session,_csrf);chatbot.responder(cliente(session),pergunta);return "redirect:/chatbot";
    }
    @PostMapping("/chatbot/feedback")
    public String feedback(@RequestParam(defaultValue="") String _csrf,@RequestParam Long mensagemId,@RequestParam boolean util,
            @RequestParam(defaultValue="") String correcao,HttpSession session,RedirectAttributes flash) {
        verificar(session,_csrf);dados.avaliar(cliente(session),mensagemId,util,correcao);
        flash.addFlashAttribute("sucesso","Avaliação registrada. Obrigado por ajudar a melhorar as recomendações.");return "redirect:/chatbot";
    }
    @ExceptionHandler({IllegalArgumentException.class,IllegalStateException.class})
    public String erro(RuntimeException erro,HttpSession session,RedirectAttributes flash,jakarta.servlet.http.HttpServletRequest request) {
        flash.addFlashAttribute("erro",erro.getMessage());
        // RNF0044: o login do chat independe de carrinho; falha na IA ou no formulário permanece no chat.
        // Se a própria página não puder carregar o cadastro, encerra a identidade para evitar ciclo de redirecionamento.
        if("GET".equals(request.getMethod())){acessoCliente.sair(session);return "redirect:/chatbot/acesso";}
        return acessoCliente.id(session)==null?"redirect:/chatbot/acesso":"redirect:/chatbot";
    }
}
