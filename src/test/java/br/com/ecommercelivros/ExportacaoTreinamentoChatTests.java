package br.com.ecommercelivros;

import br.com.ecommercelivros.model.Cliente;
import br.com.ecommercelivros.model.FeedbackChat;
import br.com.ecommercelivros.model.MensagemChat;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import java.time.Clock;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

// RNF0044: fixtures isoladas verificam exportação, preservação do feedback e ausência de campos cadastrais.
class ExportacaoTreinamentoChatTests {
    @Test void exportaDoisHistoricosEFeedbackNegativoSemTransformaLoEmRespostaCorreta(){
        var clientes=mock(ClienteRepository.class);var mensagens=mock(MensagemChatRepository.class);
        var feedbacks=mock(FeedbackChatRepository.class);var dados=mock(ChatbotDadosService.class);
        var json=JsonMapper.builder().build();
        var a=new Cliente();a.setId(1L);a.setCpf("CPF_QUE_NAO_DEVE_SAIR");a.setEmail("email-privado@exemplo.com");
        var b=new Cliente();b.setId(2L);
        when(clientes.findAll()).thenReturn(List.of(a,b));
        String contexto="{\"cliente\":\"cliente-1\",\"preferencias\":[],\"interesses\":\"\",\"catalogo\":[],\"comprasEntregues\":[{\"pedidoId\":14,\"livroId\":2,\"titulo\":\"Tecnologia\",\"categorias\":[\"Tecnologia\"],\"quantidade\":1}]}";
        when(dados.preparar(1L)).thenReturn(new ChatbotDadosService.Preparacao(contexto,List.of()));
        when(dados.preparar(2L)).thenReturn(new ChatbotDadosService.Preparacao(contexto.replace("cliente-1","cliente-2").replace("Tecnologia","História"),List.of()));
        var feedback=mock(FeedbackChat.class);when(feedback.getMensagemId()).thenReturn(7L);
        when(feedback.isUtil()).thenReturn(false);when(feedback.getCorrecao()).thenReturn("Reconheça a compra entregue.");
        when(feedbacks.findByMensagem_Cliente_Id(1L)).thenReturn(List.of(feedback));
        when(feedbacks.findByMensagem_Cliente_Id(2L)).thenReturn(List.of());
        var mensagem=new MensagemChat();mensagem.setPergunta("Já comprei?");mensagem.setResposta("Resposta rejeitada.");
        mensagem.setModelo("fixture");mensagem.setContexto(contexto);
        when(mensagens.findByIdAndClienteId(7L,1L)).thenReturn(Optional.of(mensagem));
        var service=new ExportacaoTreinamentoChatService(clientes,mensagens,feedbacks,dados,json,Clock.systemUTC());
        var resultado=service.exportar();
        assertEquals(2,resultado.clientesComCompras());assertEquals(1,resultado.totalAvaliacoes());
        assertFalse(resultado.clientes().getFirst().avaliacoes().getFirst().util());
        String saida=json.writeValueAsString(resultado);
        assertFalse(saida.contains("CPF_QUE_NAO_DEVE_SAIR"));assertFalse(saida.contains("email-privado"));
        assertTrue(saida.contains("Resposta rejeitada."));assertTrue(saida.contains("Reconheça a compra entregue."));
    }

    @Test void impedeTreinamentoSemMassaMinimaDoEnunciado(){
        var clientes=mock(ClienteRepository.class);when(clientes.findAll()).thenReturn(List.of());
        var service=new ExportacaoTreinamentoChatService(clientes,mock(MensagemChatRepository.class),
            mock(FeedbackChatRepository.class),mock(ChatbotDadosService.class),JsonMapper.builder().build(),Clock.systemUTC());
        assertThrows(IllegalStateException.class,service::exportar);
    }
}
