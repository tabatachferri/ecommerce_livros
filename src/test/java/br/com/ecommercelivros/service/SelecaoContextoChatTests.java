package br.com.ecommercelivros.service;
import java.math.BigDecimal;
import java.util.*;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;
import static org.junit.jupiter.api.Assertions.*;

// RNF0044: verifica recuperação de fatos; não simula geração, feedback ou qualidade do modelo.
class SelecaoContextoChatTests {
    final JsonMapper json=JsonMapper.builder().build();final SelecaoContextoChat selecao=new SelecaoContextoChat(json);
    final List<ChatbotDadosService.LivroContexto> livros=List.of(
        livro(1L,"Curso Intensivo de Python","Tecnologia"),livro(2L,"Entendendo Algoritmos","Tecnologia"),
        livro(3L,"1984","Literatura"),livro(4L,"A revolução dos bichos","Literatura"));
    ChatbotDadosService.LivroContexto livro(Long id,String titulo,String categoria){return new ChatbotDadosService.LivroContexto(id,titulo,"Autor",List.of(categoria),"Sinopse",BigDecimal.TEN,10);}
    String contexto(List<String> preferencias,Long comprado){
        var l=livros.stream().filter(x->x.id().equals(comprado)).findFirst().orElseThrow();
        return json.writeValueAsString(new ChatbotDadosService.ContextoIA("cliente-1",preferencias,"",livros,
            List.of(new ChatbotDadosService.CompraAnterior(14L,l.id(),l.titulo(),l.categorias(),1))));
    }
    List<Long> ids(String c,String p){return json.readValue(selecao.selecionar(c,p),ChatbotDadosService.ContextoIA.class).catalogo().stream().map(ChatbotDadosService.LivroContexto::id).toList();}
    @Test void historicosDistintosSelecionamNovidadesDistintas(){
        assertEquals(List.of(2L),ids(contexto(List.of(),1L),"Qual livro combina com meu perfil?"));
        assertEquals(List.of(4L),ids(contexto(List.of(),3L),"Qual livro combina com meu perfil?"));
    }
    @Test void preferenciaDeclaradaPodeDiferirDoHistorico(){assertEquals(List.of(1L,2L),ids(contexto(List.of("Tecnologia"),3L),"Recomende uma novidade."));}
    @Test void buscaDeCategoriaNaoMisturaOutras(){assertEquals(List.of(1L,2L),ids(contexto(List.of("Literatura"),3L),"Liste livros de Tecnologia."));}
    @Test void duvidaSobreTituloExplicitoNaoViraRecomendacao(){assertEquals(List.of(3L),ids(contexto(List.of("Tecnologia"),1L),"Qual é o tema de 1984?"));}
    @Test void comprasEPreferenciasOriginaisContinuamNoContexto(){
        var r=json.readValue(selecao.selecionar(contexto(List.of(),1L),"Recomende um livro"),ChatbotDadosService.ContextoIA.class);
        assertEquals(List.of(),r.preferencias());assertEquals(14L,r.comprasEntregues().getFirst().pedidoId());
    }
    @Test void buscaCurtaReconheceTermoDoTitulo(){assertEquals(List.of(1L),ids(contexto(List.of(),3L),"Quero saber sobre Python"));}
}
