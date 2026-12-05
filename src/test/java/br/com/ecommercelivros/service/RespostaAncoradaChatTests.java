package br.com.ecommercelivros.service;
import java.util.*;
import java.math.BigDecimal;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;
import static org.junit.jupiter.api.Assertions.*;

// RNF0044: testa validação de dados estruturados, sem simular respostas de IA na demonstração.
class RespostaAncoradaChatTests {
    final JsonMapper json=JsonMapper.builder().build();final RespostaAncoradaChat resposta=new RespostaAncoradaChat(json);
    String contexto(boolean busca){
        var python=new ChatbotDadosService.LivroContexto(1L,"Curso Intensivo de Python","Eric Matthes",List.of("Tecnologia"),"Programação",BigDecimal.TEN,10);
        var algoritmos=new ChatbotDadosService.LivroContexto(2L,"Entendendo Algoritmos","Aditya Y. Bhargava",List.of("Tecnologia"),"Algoritmos",BigDecimal.TEN,10);
        return json.writeValueAsString(new ChatbotDadosService.ContextoIA("cliente-3",List.of("Tecnologia"),"",
            busca?List.of(python,algoritmos):List.of(algoritmos),
            List.of(new ChatbotDadosService.CompraAnterior(15L,1L,python.titulo(),python.categorias(),1))));
    }
    @Test void reconhecimentoDeCompraVemDosFatosDoCliente(){
        var texto=resposta.apresentar(contexto(false),"recomendacao","{\"livroId\":2}");
        assertTrue(texto.startsWith("Sugestão: “Entendendo Algoritmos”"));
        assertTrue(texto.contains("Compras entregues registradas: “Curso Intensivo de Python”"));
        assertFalse(texto.contains("Fundamentos de Tecnologia"));
    }
    @Test void livroInventadoOuCompraNaJustificativaSaoRejeitados(){
        assertThrows(IllegalStateException.class,()->resposta.apresentar(contexto(false),"recomendacao","{\"livroId\":99,\"justificativa\":\"Bom.\"}"));
        assertThrows(IllegalStateException.class,()->resposta.apresentar(contexto(false),"recomendacao","{\"livroId\":2,\"justificativa\":\"Você já comprou este livro.\"}"));
    }
    @Test void buscaIncluiCompradosERejeitaOmissao(){
        String texto=resposta.apresentar(contexto(true),"busca","{\"livros\":[1,2]}");
        assertTrue(texto.contains("Python"));assertTrue(texto.contains("Algoritmos"));
        assertThrows(IllegalStateException.class,()->resposta.apresentar(contexto(true),"busca","{\"livros\":[2]}"));
    }
    @Test void duvidasETemasContinuamGeracaoLivre(){
        assertEquals("livre",resposta.tipo("Qual é o tema de 1984?"));
        assertEquals("conteudo",resposta.tipo("Que temas estudar? Sugira uma sequência."));
        assertEquals("recomendacao",resposta.tipo("Recomende um livro de Tecnologia"));
    }
}
