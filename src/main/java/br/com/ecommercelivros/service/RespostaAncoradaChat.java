package br.com.ecommercelivros.service;

import java.text.Normalizer;
import java.util.*;
import org.springframework.stereotype.Component;
import tools.jackson.databind.json.JsonMapper;

// RNF0044: a IA escolhe a indicação; IDs, autoria e compras exibidas são conferidos nos fatos do cliente.
// A saída estruturada evita apresentar como fato uma compra inventada pelo texto livre do modelo.
@Component
public class RespostaAncoradaChat {
    private final JsonMapper json;
    public RespostaAncoradaChat(JsonMapper json){this.json=json;}
    private String normalizar(String texto){return Normalizer.normalize(texto,Normalizer.Form.NFD).replaceAll("\\p{M}","").toLowerCase(Locale.ROOT);}
    public boolean conteudo(String pergunta){return normalizar(pergunta).matches("(?s).*(sequencia|que temas|quais temas|conteudos|assuntos).*");}
    public String tipo(String pergunta){
        String p=normalizar(pergunta);
        if(conteudo(pergunta))return "conteudo";
        if(p.matches("(?s).*(recomend|sugest|sugir|indiqu|combina|meu perfil).*"))return "recomendacao";
        if(p.matches("(?s).*(liste|quais livros|livros disponiveis|livros da categoria).*"))return "busca";
        return "livre";
    }
    public Map<String,Object> esquema(String contexto,String tipo){
        var c=json.readValue(contexto,ChatbotDadosService.ContextoIA.class);
        var ids=c.catalogo().stream().map(ChatbotDadosService.LivroContexto::id).toList();
        if(ids.isEmpty())throw new IllegalArgumentException("Não há livros compatíveis no catálogo atual.");
        // A IA escolhe o livro; a apresentação utiliza a sinopse cadastrada, evitando justificativas com títulos inventados.
        if(tipo.equals("recomendacao"))return Map.of("type","object","properties",Map.of(
            // Esta etapa só recebe pedidos autorizados pela política; recusar acontece ANTES da seleção.
            "livroId",Map.of("type","integer","enum",ids)),"required",List.of("livroId"),"additionalProperties",false);
        if(tipo.equals("conteudo"))return Map.of("type","object","properties",Map.of("topicos",Map.of("type","array",
            "items",Map.of("type","string","enum",topicos(c)),"minItems",Math.min(3,topicos(c).size()),"maxItems",5,"uniqueItems",true)),
            "required",List.of("topicos"),"additionalProperties",false);
        return Map.of("type","object","properties",Map.of("livros",Map.of("type","array",
            "items",Map.of("type","integer","enum",ids),"minItems",ids.size(),"maxItems",ids.size(),"uniqueItems",true)),
            "required",List.of("livros"),"additionalProperties",false);
    }
    public String instrucao(String contexto,String tipo){
        String tarefa=tipo.equals("recomendacao")?
            "A política já autorizou o pedido com o catálogo. Escolha o livroId mais adequado entre os candidatos atuais, todos cadastrados. Para um pedido geral de categoria ou tema, um candidato compatível já atende; ausência de compras não impede recomendar. Não invente IDs. Os fatos serão apresentados pelo banco.":
            tipo.equals("conteudo")?"Organize em topicos uma sequência curta de estudo, escolhendo assuntos entre os trechos reais das sinopses disponíveis. Não indique livros nem autores.":
            "Retorne em livros todos os IDs do catálogo fornecido, uma vez cada. Não omita livros já comprados: disponibilidade e compra são coisas diferentes.";
        return tarefa+"\nResponda no JSON definido por este esquema: "+json.writeValueAsString(esquema(contexto,tipo));
    }
    // RNF0044: os assuntos possíveis vêm das sinopses atuais; a IA define a seleção e a sequência.
    private List<String> topicos(ChatbotDadosService.ContextoIA c){
        var assuntos=c.catalogo().stream().flatMap(l->Arrays.stream(l.sinopse().split("[,.;]")))
            .map(String::trim).filter(t->t.length()>4).distinct().limit(24).toList();
        return assuntos.isEmpty()?c.catalogo().stream().map(ChatbotDadosService.LivroContexto::titulo).toList():assuntos;
    }
    public String apresentar(String contexto,String tipo,String resposta){
        var c=json.readValue(contexto,ChatbotDadosService.ContextoIA.class);var r=json.readTree(resposta);
        if(tipo.equals("conteudo")){
            var permitidos=new HashSet<>(topicos(c));var escolhidos=new ArrayList<String>();
            for(var item:r.path("topicos")){
                String assunto=item.asText();if(!permitidos.contains(assunto))throw new IllegalStateException("Assunto fora das sinopses.");
                if(!escolhidos.contains(assunto))escolhidos.add(assunto);
            }
            if(escolhidos.isEmpty())throw new IllegalStateException("A IA não selecionou assuntos de estudo.");
            var texto=new StringBuilder("Sequência sugerida de assuntos presentes nas sinopses do catálogo:\n");
            for(int i=0;i<escolhidos.size();i++)texto.append(i+1).append(") ").append(escolhidos.get(i)).append("\n");
            return texto.toString().trim();
        }
        if(tipo.equals("busca")){
            var recebidos=new HashSet<Long>();for(var id:r.path("livros"))recebidos.add(id.asLong());
            var esperados=new HashSet<>(c.catalogo().stream().map(ChatbotDadosService.LivroContexto::id).toList());
            if(!recebidos.equals(esperados))throw new IllegalStateException("A IA omitiu livros da busca.");
            return "Livros encontrados no catálogo:\n"+String.join("\n",c.catalogo().stream().map(l->"• “"+l.titulo()+"”, de "+l.autor()+" — R$ "+l.preco()).toList());
        }
        if(!r.has("livroId") || !r.path("livroId").isIntegralNumber())throw new IllegalStateException("A IA não selecionou uma indicação válida.");
        long id=r.path("livroId").asLong();
        var livro=c.catalogo().stream().filter(l->l.id()==id).findFirst()
            .orElseThrow(()->new IllegalStateException("A IA indicou um livro fora dos candidatos."));
        if(r.has("justificativa"))throw new IllegalStateException("A IA devolveu campos não previstos.");
        String compras=c.comprasEntregues().isEmpty()?"Nenhuma compra entregue registrada.":
            String.join("; ",c.comprasEntregues().stream().map(x->"“"+x.titulo()+"”").distinct().toList());
        boolean jaComprado=c.comprasEntregues().stream().anyMatch(x->x.livroId().equals(livro.id()));
        return "Sugestão: “"+livro.titulo()+"”, de "+livro.autor()+". Sinopse do catálogo: "+livro.sinopse()+
            (jaComprado?" Este livro já consta nas suas compras entregues.":" Este livro ainda não consta nas suas compras entregues.")+
            "\n\nCompras entregues registradas: "+compras;
    }
}
