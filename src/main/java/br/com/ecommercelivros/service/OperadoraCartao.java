package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.PagamentoPedido;

/** Intervenção RN0037: separa o retorno de aceite da operadora da decisão sobre estoque/pedido.
 * Uma integração futura deve consultar o aceite usando a chave idempotente, sem duplicar cobranças. */
public interface OperadoraCartao {
    enum Situacao { ACEITA, RECUSADA, INDISPONIVEL }
    record Retorno(Situacao situacao, String referencia) {}
    Retorno validarAceite(PagamentoPedido pagamento, String chaveIdempotencia);
    String origem();
    default boolean simulacao() { return false; }
}
