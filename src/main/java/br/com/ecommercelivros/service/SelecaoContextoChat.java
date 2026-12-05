package br.com.ecommercelivros.service;

import java.text.Normalizer;
import java.util.*;
import java.util.regex.Pattern;
import org.springframework.stereotype.Component;
import tools.jackson.databind.json.JsonMapper;

// RNF0044: recupera fatos pertinentes antes da geração, reduzindo mistura de categorias pelo modelo pequeno.
// Não produz respostas prontas: a IA ajustada continua gerando o texto que será persistido e avaliado.
@Component
public class SelecaoContextoChat {
    private final JsonMapper json;
    public SelecaoContextoChat(JsonMapper json){this.json=json;}
    private String normalizar(String texto){return Normalizer.normalize(texto==null?"":texto,Normalizer.Form.NFD)
        .replaceAll("\\p{M}","").toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9 ]"," ").replaceAll("\\s+"," ").trim();}
    public String selecionar(String contexto,String pergunta){
        var ctx=json.readValue(contexto,ChatbotDadosService.ContextoIA.class);
        String q=normalizar(pergunta);
        var todos=ctx.catalogo();
        boolean recomendacao=Pattern.compile("recomend|sugest|sugir|indiqu|combina|meu perfil").matcher(q).find();
        var escolhidos=todos.stream().filter(l->{String titulo=normalizar(l.titulo());
            return !titulo.isEmpty()&&q.contains(titulo);}).toList();
        // Título/autor explícito tem prioridade sobre preferências: uma dúvida sobre 1984 não vira busca de Python.
        if(escolhidos.isEmpty())escolhidos=todos.stream().filter(l->!normalizar(l.autor()).isBlank()&&q.contains(normalizar(l.autor()))).toList();
        var categorias=new TreeSet<String>();
        todos.forEach(l->l.categorias().forEach(c->{if(q.contains(normalizar(c)))categorias.add(c);}));
        if(escolhidos.isEmpty()&&!categorias.isEmpty())escolhidos=todos.stream().filter(l->l.categorias().stream().anyMatch(categorias::contains)).toList();
        if(escolhidos.isEmpty()){
            // Termos de títulos ajudam buscas curtas, sem tratar palavras genéricas como categorias novas.
            var genericos=Set.of("curso","intensivo","nova","edicao","fundamentos","demonstracao","horizontes","percursos","sobre","para","como","guia");
            escolhidos=todos.stream().filter(l->Arrays.stream(normalizar(l.titulo()).split(" "))
                .anyMatch(t->t.length()>=4&&!genericos.contains(t)&&(" "+q+" ").contains(" "+t+" "))).toList();
        }
        if(escolhidos.isEmpty()&&recomendacao){
            var perfil=new LinkedHashSet<>(ctx.preferencias());
            // Escolha documentada: sem preferência declarada, usa a categoria predominante por unidades entregues.
            // A frequência calculada não é gravada como se tivesse sido declarada pelo cliente.
            if(perfil.isEmpty()){
                var frequencias=new TreeMap<String,Integer>();
                ctx.comprasEntregues().forEach(c->c.categorias().forEach(cat->frequencias.merge(cat,c.quantidade(),Integer::sum)));
                frequencias.entrySet().stream().sorted(Map.Entry.<String,Integer>comparingByValue().reversed().thenComparing(Map.Entry.comparingByKey()))
                    .findFirst().ifPresent(e->perfil.add(e.getKey()));
            }
            escolhidos=todos.stream().filter(l->l.categorias().stream().anyMatch(perfil::contains)).toList();
        }
        if(escolhidos.isEmpty())escolhidos=todos;
        if(recomendacao){
            var disponiveis=escolhidos.stream().filter(l->l.estoqueFisico()>0).toList();
            if(!disponiveis.isEmpty())escolhidos=disponiveis;
            var comprados=new HashSet<Long>();ctx.comprasEntregues().forEach(c->comprados.add(c.livroId()));
            var novidades=escolhidos.stream().filter(l->!comprados.contains(l.id())).toList();
            if(!novidades.isEmpty())escolhidos=novidades;
            var reais=escolhidos.stream().filter(l->!l.titulo().contains("(Demonstração)")).toList();
            if(!reais.isEmpty())escolhidos=reais;
        }
        // Conserva integralmente compras e preferências verdadeiras para reconhecer aquisições e explicar a sugestão.
        return json.writeValueAsString(new ChatbotDadosService.ContextoIA(ctx.cliente(),ctx.preferencias(),ctx.interesses(),List.copyOf(escolhidos),ctx.comprasEntregues()));
    }
}
