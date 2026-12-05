package br.com.ecommercelivros.service;

import org.springframework.stereotype.Service;

// Intervenção RNF0044: a chamada à IA ocorre fora da transação JDBC/JPA, evitando reter conexão durante a geração.
@Service
public class ChatbotService {
    private final ChatbotDadosService dados;
    private final GeradorRespostaChat gerador;
    public ChatbotService(ChatbotDadosService dados,GeradorRespostaChat gerador) {this.dados=dados;this.gerador=gerador;}
    public br.com.ecommercelivros.model.MensagemChat responder(Long clienteId,String pergunta) {
        String texto=pergunta==null?"":pergunta.trim();
        if(texto.isEmpty() || texto.length()>2000) throw new IllegalArgumentException("Escreva uma pergunta entre 1 e 2.000 caracteres.");
        var preparacao=dados.preparar(clienteId);
        // Entrega final: a integração confere o pedido no catálogo completo ANTES de selecionar candidatos.
        // O registro conserva a fotografia completa dos fatos e também as recusas para avaliação pelo cliente.
        var resposta=gerador.gerar(preparacao.contexto(),preparacao.historico(),texto);
        return dados.registrar(clienteId,texto,preparacao.contexto(),resposta);
    }
}
