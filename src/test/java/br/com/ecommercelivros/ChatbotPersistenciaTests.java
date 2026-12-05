package br.com.ecommercelivros;

import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import jakarta.persistence.EntityManager;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;
import static org.junit.jupiter.api.Assertions.*;

// RNF0044: regressão da primeira gravação, atualização e isolamento do feedback.
// Usa somente a base H2 e2e. O texto de fixture não comprova geração ou treinamento de IA.
@SpringBootTest
@ActiveProfiles("e2e")
@Transactional
class ChatbotPersistenciaTests {
    @Autowired ChatbotDadosService dados;
    @Autowired ClienteRepository clientes;
    @Autowired PreferenciaLeituraRepository preferencias;
    @Autowired FeedbackChatRepository feedbacks;
    @Autowired MensagemChatRepository mensagens;
    @Autowired EntityManager em;
    private Long clienteId;

    @BeforeEach void preparar(){
        clienteId=clientes.findAll().stream().filter(c->"historico@exemplo.com".equals(c.getEmail()))
                .findFirst().orElseThrow().getId();
    }

    @Test void primeiraAvaliacaoEAtualizacaoConservamUmaLinha(){
        var mensagem=dados.registrar(clienteId,"Pergunta de teste","{}",
                new GeradorRespostaChat.Resposta("Resposta de fixture para testar persistência.","fixture-teste"));
        dados.avaliar(clienteId,mensagem.getId(),false,"Correção informada pelo cliente.");
        feedbacks.flush();em.clear();
        var gravado=feedbacks.findById(mensagem.getId()).orElseThrow();
        assertFalse(gravado.isNew());
        assertFalse(gravado.isUtil());
        assertEquals("Correção informada pelo cliente.",gravado.getCorrecao());
        dados.avaliar(clienteId,mensagem.getId(),true,"");
        feedbacks.flush();em.clear();
        assertTrue(feedbacks.findById(mensagem.getId()).orElseThrow().isUtil());
        assertEquals(1,feedbacks.count());
    }

    @Test void preferenciasSaoInseridasEAtualizadasSemDuplicacao(){
        dados.salvarPreferencias(clienteId,List.of(),"Tecnologia");
        preferencias.flush();em.clear();
        var gravada=preferencias.findById(clienteId).orElseThrow();
        assertFalse(gravada.isNew());
        assertEquals("Tecnologia",gravada.getInteresses());
        dados.salvarPreferencias(clienteId,List.of(),"História");
        preferencias.flush();em.clear();
        assertEquals("História",preferencias.findById(clienteId).orElseThrow().getInteresses());
        assertEquals(1,preferencias.count());
    }

    // RNF0044: o feedback negativo não é apagado, mas a resposta rejeitada deixa de alimentar novas conversas.
    @Test void respostaNaoUtilEhExcluidaDoHistoricoEnviadoAoModelo(){
        var mensagem=dados.registrar(clienteId,"Pergunta de teste","{}",
                new GeradorRespostaChat.Resposta("Resposta incorreta da fixture.","fixture-teste"));
        dados.avaliar(clienteId,mensagem.getId(),false,"Corrigir a resposta.");
        em.flush();em.clear();
        assertTrue(dados.preparar(clienteId).historico().isEmpty());
        assertTrue(mensagens.existsById(mensagem.getId()));
        assertTrue(feedbacks.existsById(mensagem.getId()));
        dados.avaliar(clienteId,mensagem.getId(),true,"");
        em.flush();em.clear();
        assertEquals(1,dados.preparar(clienteId).historico().size());
    }

    @Test void clienteNaoAvaliaRespostaDeOutroCliente(){
        var mensagem=dados.registrar(clienteId,"Pergunta de teste","{}",
                new GeradorRespostaChat.Resposta("Resposta de fixture.","fixture-teste"));
        // Fixture isolada: o segundo cadastro serve apenas para verificar a propriedade da mensagem.
        var outro=new Cliente();outro.setNome("Outro cliente do teste");outro.setCpf("52998224725");
        outro.setEmail("outro-chat@exemplo.com");outro.setSenha("hash-da-fixture");clientes.saveAndFlush(outro);
        assertThrows(IllegalArgumentException.class,()->dados.avaliar(outro.getId(),mensagem.getId(),true,""));
        assertFalse(feedbacks.existsById(mensagem.getId()));
    }
}
