package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.OperadoraCartao;
import br.com.ecommercelivros.service.OperadoraSimulada;
import java.util.List;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

// Intervenção RN0037: o guia acompanha a operadora efetivamente ativa,
// sem ativar simulação ou expor a massa de testes na execução comum.
@ControllerAdvice(assignableTypes = {CompraController.class, AdminPedidoController.class})
public class SimulacaoPagamentoAdvice {
    private final OperadoraCartao operadora;

    public SimulacaoPagamentoAdvice(OperadoraCartao operadora) {
        this.operadora = operadora;
    }

    // Intervenção: fornece o guia apenas ao renderizar páginas GET; os POSTs não
    // acrescentam esses atributos às URLs dos redirecionamentos da compra.
    @ModelAttribute
    public void prepararGuia(HttpServletRequest request, Model model) {
        if (!"GET".equals(request.getMethod())) return;
        model.addAttribute("simulacaoPagamento", simulacaoPagamento());
        model.addAttribute("cenariosPagamentoSimulado", cenariosPagamentoSimulado());
    }

    public boolean simulacaoPagamento() { return operadora.simulacao(); }

    public List<OperadoraSimulada.Cenario> cenariosPagamentoSimulado() {
        return operadora.simulacao() ? OperadoraSimulada.cenarios() : List.of();
    }
}
