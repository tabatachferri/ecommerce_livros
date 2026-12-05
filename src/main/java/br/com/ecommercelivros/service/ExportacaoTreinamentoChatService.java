package br.com.ecommercelivros.service;

import br.com.ecommercelivros.repository.*;
import java.time.Clock;
import java.time.Instant;
import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.json.JsonMapper;

// RNF0044 (IA): exporta dados efetivamente registrados para preparar o ajuste fino e rastrear a origem dos exemplos.
@Service
@Transactional(readOnly=true)
public class ExportacaoTreinamentoChatService {
    private final ClienteRepository clientes;
    private final MensagemChatRepository mensagens;
    private final FeedbackChatRepository feedbacks;
    private final ChatbotDadosService dados;
    private final JsonMapper json;
    private final Clock relogio;

    public ExportacaoTreinamentoChatService(ClienteRepository clientes,MensagemChatRepository mensagens,
            FeedbackChatRepository feedbacks,ChatbotDadosService dados,JsonMapper json,Clock relogio) {
        this.clientes=clientes;this.mensagens=mensagens;this.feedbacks=feedbacks;this.dados=dados;this.json=json;this.relogio=relogio;
    }

    public record Avaliacao(Long mensagemId,String pergunta,String respostaOriginal,String modelo,boolean util,
                            String correcao,ChatbotDadosService.ContextoIA contextoDaResposta) { }
    public record ClienteTreinamento(Long clienteId,ChatbotDadosService.ContextoIA contextoAtual,List<Avaliacao> avaliacoes) { }
    public record Exportacao(String formato,String exportadoEm,String criterioHistorico,
                             List<ClienteTreinamento> clientes,long clientesComCompras,long totalAvaliacoes) { }

    public Exportacao exportar() {
        var resultado=new ArrayList<ClienteTreinamento>();
        for(var cliente:clientes.findAll()) {
            if(!cliente.isAtivo()) continue;
            var atual=json.readValue(dados.preparar(cliente.getId()).contexto(),ChatbotDadosService.ContextoIA.class);
            var avaliacoes=new ArrayList<Avaliacao>();
            // Intervenção: exporta todas as avaliações, inclusive as antigas, sem depender das vinte mensagens exibidas na tela.
            for(var feedback:feedbacks.findByMensagem_Cliente_Id(cliente.getId())) {
                var mensagem=mensagens.findByIdAndClienteId(feedback.getMensagemId(),cliente.getId()).orElseThrow();
                var contexto=json.readValue(mensagem.getContexto(),ChatbotDadosService.ContextoIA.class);
                avaliacoes.add(new Avaliacao(feedback.getMensagemId(),mensagem.getPergunta(),mensagem.getResposta(),
                    mensagem.getModelo(),feedback.isUtil(),feedback.getCorrecao(),contexto));
            }
            // Intervenção: IDs substituem a identificação cadastral; CPF, nome, e-mail, senha, endereço e cartão não são exportados.
            resultado.add(new ClienteTreinamento(cliente.getId(),atual,List.copyOf(avaliacoes)));
        }
        long comCompras=resultado.stream().filter(c->!c.contextoAtual().comprasEntregues().isEmpty()).count();
        long avaliacoes=resultado.stream().mapToLong(c->c.avaliacoes().size()).sum();
        if(comCompras<2) throw new IllegalStateException("A demonstração precisa de dois clientes com compras entregues. Confira os históricos antes de preparar o treinamento.");
        if(avaliacoes==0) throw new IllegalStateException("Registre avaliações reais das respostas no chatbot antes de preparar o treinamento.");
        // Intervenção: feedback negativo preserva o erro e a correção para revisão; não é convertido automaticamente em resposta correta.
        return new Exportacao("livraria-hf-rnf0044-v1",Instant.now(relogio).toString(),"Somente compras ENTREGUE",
            List.copyOf(resultado),comCompras,avaliacoes);
    }
}
