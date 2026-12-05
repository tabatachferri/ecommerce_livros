package br.com.ecommercelivros.service;

import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;
import static org.junit.jupiter.api.Assertions.*;

// RNF0044: verifica os fatos fornecidos ao modelo; não simula aprovação de qualidade ou treinamento.
class IaLocalOllamaContextoTests {
    private final IaLocalOllama ia=new IaLocalOllama(JsonMapper.builder().build(),false,"http://127.0.0.1:11434","modelo-teste");

    @Test void compraRecebidaEhRelacionadaAoLivroPeloId(){
        String contexto="""
            {"preferencias":["Tecnologia"],"interesses":"Programação",
             "comprasEntregues":[{"pedidoId":14,"livroId":2,"titulo":"Tecnologia histórica","categorias":["Tecnologia"]}],
             "catalogo":[{"id":2,"titulo":"Tecnologia atual","categorias":["Tecnologia"]}]}
            """;
        String texto=ia.formatarContexto(contexto);
        assertTrue(texto.contains("Pedido #14: Tecnologia histórica"));
        assertTrue(texto.contains("Título: Tecnologia atual"));
        assertTrue(texto.contains("JÁ COMPRADO: SIM"));
        assertFalse(texto.contains("Nenhuma compra entregue"));
    }

    @Test void livroSemCompraNaoEhMarcadoComoAdquirido(){
        String texto=ia.formatarContexto("{\"preferencias\":[],\"comprasEntregues\":[],\"catalogo\":[{\"id\":3,\"titulo\":\"História\"}]}");
        assertTrue(texto.contains("Nenhuma compra entregue registrada"));
        assertTrue(texto.contains("JÁ COMPRADO: NÃO"));
    }

    @Test void integracaoDesabilitadaNaoFabricaResposta(){
        assertThrows(IllegalStateException.class,()->ia.gerar("{}",java.util.List.of(),"Olá"));
    }
}
