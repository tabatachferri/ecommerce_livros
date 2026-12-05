package br.com.ecommercelivros.service;
import java.util.List;
// Intervenção RNF0044: separa a geração real de texto da persistência; testes não são confundidos com treinamento.
public interface GeradorRespostaChat {
    record Turno(String pergunta,String resposta) { }
    record Resposta(String texto,String modelo) { }
    Resposta gerar(String contexto,List<Turno> historico,String pergunta);
}
