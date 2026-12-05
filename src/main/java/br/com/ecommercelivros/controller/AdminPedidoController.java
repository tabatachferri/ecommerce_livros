package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.PagamentoService;
import br.com.ecommercelivros.service.EntregaService;
import br.com.ecommercelivros.service.AcessoAdministrador;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/** Intervenção RN0037/RN0038: substitui a listagem fictícia por pedidos e validações persistidos. */
@Controller
public class AdminPedidoController {
    private final PagamentoService pagamentos;
    private final EntregaService entregas;
    private final AcessoAdministrador acesso;

    // Intervenção RF0039/RF0040: reutiliza os serviços de transição e a identidade administrativa validada na sessão.
    public AdminPedidoController(PagamentoService pagamentos, EntregaService entregas, AcessoAdministrador acesso) {
        this.pagamentos = pagamentos;
        this.entregas = entregas;
        this.acesso = acesso;
    }

    @GetMapping("/admin/pedidos")
    public String pedidos(Model model) {
        // Intervenção: a tela apenas apresenta o estado real e identifica a operadora de demonstração.
        model.addAttribute("pedidos", pagamentos.pedidos());
        model.addAttribute("simulacao", pagamentos.simulacao());
        return "admin-pedidos";
    }

    @PostMapping("/admin/pedidos/{pedidoId}/validar-pagamento")
    public String validarPagamento(@PathVariable Long pedidoId, HttpServletRequest request,
                                   RedirectAttributes flash) {
        // Intervenção RN0037/RN0038/RN0028: o navegador envia somente o pedido; a decisão e a baixa são do serviço.
        pagamentos.validar(pedidoId, ator(request));
        flash.addFlashAttribute("sucesso", "Validação consultada. Confira o resultado registrado no pedido #" + pedidoId + ".");
        return "redirect:/admin/pedidos";
    }

    @PostMapping("/admin/pedidos/{pedidoId}/despachar")
    public String despachar(@PathVariable Long pedidoId, HttpServletRequest request, RedirectAttributes flash) {
        // Intervenção RF0039/RN0039: o interceptor exige administrador e CSRF; o serviço aceita somente venda APROVADA.
        entregas.despachar(pedidoId, acesso.usuario(request));
        flash.addFlashAttribute("sucesso", "Despacho registrado para o pedido #" + pedidoId + ".");
        return "redirect:/admin/pedidos";
    }

    @PostMapping("/admin/pedidos/{pedidoId}/confirmar-entrega")
    public String confirmarEntrega(@PathVariable Long pedidoId, HttpServletRequest request, RedirectAttributes flash) {
        // Intervenção RF0040/RN0040: registra a confirmação com o administrador real, sem receber status escolhido no navegador.
        entregas.confirmarEntrega(pedidoId, acesso.usuario(request));
        flash.addFlashAttribute("sucesso", "Entrega confirmada para o pedido #" + pedidoId + ".");
        return "redirect:/admin/pedidos";
    }

    // Intervenção RNF0012: mantém o responsável local já usado na compra, sem simular autenticação.
    private String ator(HttpServletRequest request) {
        return request.getUserPrincipal() == null
                ? "operador-local/" + System.getProperty("user.name", "nao-identificado")
                : request.getUserPrincipal().getName();
    }

    // Intervenção: falhas de regra ou concorrência voltam à listagem, sem expor SQL ou dados de cartão.
    @ExceptionHandler({IllegalArgumentException.class, IllegalStateException.class, DataAccessException.class})
    public String erroPagamento(Exception exception, HttpServletRequest request, RedirectAttributes flash) {
        // Intervenção: separa erros das novas transições para orientar a correção sem quebrar as mensagens de pagamento existentes.
        boolean entrega = request.getRequestURI().endsWith("/despachar")
                || request.getRequestURI().endsWith("/confirmar-entrega");
        flash.addFlashAttribute(entrega ? "erroEntrega" : "erro", exception instanceof DataAccessException
                ? "Não foi possível concluir a operação agora. Atualize os pedidos e tente novamente."
                : exception.getMessage());
        return "redirect:/admin/pedidos";
    }
}
