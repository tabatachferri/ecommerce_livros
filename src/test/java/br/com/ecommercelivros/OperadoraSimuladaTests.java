package br.com.ecommercelivros;

import br.com.ecommercelivros.controller.SimulacaoPagamentoAdvice;
import br.com.ecommercelivros.model.PagamentoPedido;
import br.com.ecommercelivros.service.*;
import java.util.Base64;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;
import static org.junit.jupiter.api.Assertions.*;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.ui.ExtendedModelMap;

// Intervenção RN0037: testa o catálogo da tela contra o retorno efetivo, sem acesso ao banco pessoal.
class OperadoraSimuladaTests {
    private final ProtecaoDados protecao = new ProtecaoDados(Base64.getEncoder().encodeToString(new byte[32]));
    private final OperadoraSimulada operadora = new OperadoraSimulada(protecao);

    static java.util.stream.Stream<OperadoraSimulada.Cenario> cenarios() {
        return OperadoraSimulada.cenarios().stream();
    }

    @ParameterizedTest @MethodSource("cenarios")
    void cadaCartaoDivulgadoExecutaSeuCenario(OperadoraSimulada.Cenario cenario) {
        var resultado=validar(cenario.numero());
        assertEquals(cenario.situacao(),resultado.situacao());
        assertFalse(resultado.referencia().contains(cenario.numero()));
        assertEquals(resultado,validar(cenario.numero()));
    }

    @Test void numeroNaoMapeadoNaoEhAprovadoPelosUltimosDigitos() {
        var resultado=validar("4000000000001111");
        assertEquals(OperadoraCartao.Situacao.INDISPONIVEL,resultado.situacao());
        assertTrue(resultado.referencia().endsWith("-CARTAO_NAO_MAPEADO"));
    }

    // Intervenção: a massa sintética só é oferecida à tela quando a operadora ativa é simulada.
    @Test void guiaDisponivelNaSimulacao() {
        var guia=new SimulacaoPagamentoAdvice(operadora);
        assertTrue(guia.simulacaoPagamento());
        assertEquals(5,guia.cenariosPagamentoSimulado().size());
    }

    @Test void guiaAusenteSemSimulacao() {
        var guia=new SimulacaoPagamentoAdvice(new OperadoraNaoConfigurada());
        assertFalse(guia.simulacaoPagamento());
        assertTrue(guia.cenariosPagamentoSimulado().isEmpty());
    }

    // Intervenção: o guia aparece no GET e não polui redirecionamentos dos formulários.
    @Test void renderizacaoGetRecebeCenariosAtivos() {
        var model=new ExtendedModelMap();
        new SimulacaoPagamentoAdvice(operadora).prepararGuia(new MockHttpServletRequest("GET","/checkout"),model);
        assertEquals(true,model.get("simulacaoPagamento"));
        assertEquals(OperadoraSimulada.cenarios(),model.get("cenariosPagamentoSimulado"));
    }

    @Test void envioPostNaoRecebeAtributosDoGuia() {
        var model=new ExtendedModelMap();
        new SimulacaoPagamentoAdvice(operadora).prepararGuia(new MockHttpServletRequest("POST","/checkout/cartao"),model);
        assertTrue(model.isEmpty());
    }

    // Entrega final: três números diferentes, não três cadastros do mesmo cartão.
    @Test void tresCartoesDistintosDaDemonstracaoSaoAprovados() {
        var numeros=OperadoraSimulada.cenarios().stream()
            .filter(c->c.situacao()==OperadoraCartao.Situacao.ACEITA)
            .map(OperadoraSimulada.Cenario::numero).toList();
        assertEquals(3,numeros.size());
        assertEquals(3,new java.util.HashSet<>(numeros).size());
        assertTrue(numeros.contains("4012888888881881"));
        numeros.forEach(n->assertEquals(OperadoraCartao.Situacao.ACEITA,validar(n).situacao()));
    }

    private OperadoraCartao.Retorno validar(String numero) {
        var pagamento=new PagamentoPedido();
        pagamento.setNumeroProtegido(protecao.protegerCartao(numero));
        return operadora.validarAceite(pagamento,"pedido-teste");
    }
}
