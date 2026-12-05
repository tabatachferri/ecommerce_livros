package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.PagamentoPedido;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Intervenção: o ambiente normal aguarda uma integração real, sem aprovar nem recusar por suposição. */
@Component
@Profile("!e2e & !demonstracao")
public class OperadoraNaoConfigurada implements OperadoraCartao {
    @Override public Retorno validarAceite(PagamentoPedido pagamento, String chaveIdempotencia) {
        return new Retorno(Situacao.INDISPONIVEL, "SEM-INTEGRACAO");
    }
    @Override public String origem() { return "Operadora não configurada"; }
}
