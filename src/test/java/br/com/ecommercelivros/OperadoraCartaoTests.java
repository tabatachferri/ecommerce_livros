package br.com.ecommercelivros;

import br.com.ecommercelivros.model.PagamentoPedido;
import br.com.ecommercelivros.service.*;
import org.junit.jupiter.api.Test;
import java.util.Base64;
import static org.junit.jupiter.api.Assertions.*;

/** Intervenção: garante que ausência de integração e números fora da massa sintética nunca aprovem pagamentos. */
class OperadoraCartaoTests {
    @Test void ambienteNormalSemIntegracaoNaoAprovaNemReprovaPorSuposicao() {
        OperadoraCartao operadora=new OperadoraNaoConfigurada();
        assertFalse(operadora.simulacao());
        assertEquals(OperadoraCartao.Situacao.INDISPONIVEL,operadora.validarAceite(new PagamentoPedido(),"1-1").situacao());
    }

    @Test void simuladorNaoUsaSomenteFinalDoCartaoParaAprovar() {
        // Intervenção: chave exclusiva do teste e cartão com mesmo final de um sintético aceito.
        ProtecaoDados protecao=new ProtecaoDados(Base64.getEncoder().encodeToString(new byte[32]));
        PagamentoPedido pagamento=new PagamentoPedido();
        pagamento.setNumeroProtegido(protecao.protegerCartao("4999999999991111"));
        OperadoraCartao operadora=new OperadoraSimulada(protecao);
        assertTrue(operadora.simulacao());
        assertEquals(OperadoraCartao.Situacao.INDISPONIVEL,operadora.validarAceite(pagamento,"1-1").situacao());
    }
}
