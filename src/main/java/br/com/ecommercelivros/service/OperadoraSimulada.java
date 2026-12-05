package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.PagamentoPedido;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;
import java.util.List;

/** Intervenção: retornos acadêmicos determinísticos SOMENTE nos perfis de testes/demonstração.
 * Os números sintéticos não acionam instituição financeira nem representam autorização real. */
@Component
@Profile({"e2e", "demonstracao"})
public class OperadoraSimulada implements OperadoraCartao {
    // Intervenção RN0037: catálogo único alimenta o simulador e a orientação das telas,
    // evitando divergência entre os cartões divulgados e os resultados executados.
    public record Cenario(String bandeira, String numero, Situacao situacao, String resultado) { }
    private static final List<Cenario> CENARIOS = List.of(
        new Cenario("Visa", "4111111111111111", Situacao.ACEITA, "Aprovação simulada"),
        new Cenario("Mastercard", "5555555555554444", Situacao.ACEITA, "Aprovação simulada"),
        // Entrega final: terceiro cartão sintético distinto permite demonstrar três cartões e cupom.
        // A aprovação continua restrita aos números explícitos; os cenários negativos são preservados.
        new Cenario("Visa", "4012888888881881", Situacao.ACEITA, "Aprovação simulada"),
        new Cenario("Visa", "4000000000000002", Situacao.RECUSADA, "Recusa simulada"),
        new Cenario("Visa", "4000000000009995", Situacao.INDISPONIVEL, "Indisponibilidade simulada")
    );
    public static List<Cenario> cenarios() { return CENARIOS; }
    private final ProtecaoDados protecao;
    public OperadoraSimulada(ProtecaoDados protecao) { this.protecao = protecao; }

    @Override public Retorno validarAceite(PagamentoPedido pagamento, String chaveIdempotencia) {
        // Intervenção: o simulador não aprova números arbitrários nem utiliza apenas os últimos quatro dígitos.
        String numero = protecao.lerCartao(pagamento.getNumeroProtegido());
        var cenario = CENARIOS.stream().filter(c -> c.numero().equals(numero)).findFirst();
        Situacao situacao = cenario.map(Cenario::situacao).orElse(Situacao.INDISPONIVEL);
        // Intervenção: referência técnica distingue cartão não mapeado sem expor seu número nos logs.
        String motivo = cenario.isEmpty() ? "-CARTAO_NAO_MAPEADO" : "";
        return new Retorno(situacao, "SIM-" + chaveIdempotencia + "-" + situacao + motivo);
    }
    @Override public String origem() { return "OPERADORA SIMULADA — ambiente acadêmico"; }
    @Override public boolean simulacao() { return true; }
}
