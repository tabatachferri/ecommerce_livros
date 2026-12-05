package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.form.SolicitacaoTrocaForm;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import jakarta.servlet.http.*;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import java.util.UUID;

/** Intervenção RF0041/RN0043/RN0046: compras, trocas, cupons e notificações reais do cliente da sessão. */
@Controller
public class TrocaController {
    private final CompraService compras;
    private final TrocaService trocas;
    private final PedidoCompraRepository pedidos;
    private final CupomRepository cupons;

    public TrocaController(CompraService compras, TrocaService trocas, PedidoCompraRepository pedidos, CupomRepository cupons) {
        this.compras = compras; this.trocas = trocas; this.pedidos = pedidos; this.cupons = cupons;
    }

    private String carrinhoId(HttpSession sessao) {
        Object id = sessao.getAttribute("carrinhoCompraId");
        if (id == null) throw new IllegalArgumentException("Selecione o cliente no catálogo para consultar suas compras.");
        return id.toString();
    }

    @GetMapping("/minhas-compras")
    public String minhasCompras(Model modelo, HttpSession sessao) {
        if (sessao.getAttribute("carrinhoCompraId") == null) return "redirect:/livros";
        CarrinhoCompra atual = compras.carrinho(carrinhoId(sessao));
        // RF0031/RF0041: carrinho visitante não possui histórico pessoal; encaminha ao acesso em vez de falhar.
        if(atual.getCliente()==null)return "redirect:/chatbot/acesso";
        Long clienteId = atual.getCliente().getId();
        // Intervenção: nenhum clienteId enviado pelo navegador amplia a consulta de compras ou créditos.
        modelo.addAttribute("cliente", atual.getCliente());
        modelo.addAttribute("pedidos", pedidos.findByClienteIdOrderByIdDesc(clienteId));
        modelo.addAttribute("trocas", trocas.doCliente(clienteId));
        modelo.addAttribute("notificacoes", trocas.notificacoesDoCliente(clienteId));
        modelo.addAttribute("cupons", cupons.findByClienteIdOrderByIdDesc(clienteId));
        return "minhas-compras";
    }

    @GetMapping("/troca")
    public String solicitar(@RequestParam(required=false) Long pedidoId, Model modelo, HttpSession sessao) {
        if (pedidoId == null) return "redirect:/minhas-compras";
        PedidoCompra pedido = compras.pedido(pedidoId, carrinhoId(sessao));
        modelo.addAttribute("pedido", pedido); modelo.addAttribute("saldoTroca", trocas.saldo(pedido));
        // Intervenção: chave técnica de idempotência não acrescenta um campo de negócio ao DRS.
        modelo.addAttribute("chaveSolicitacao", UUID.randomUUID().toString());
        return "troca";
    }

    @PostMapping("/pedidos/{pedidoId}/trocas")
    public String registrar(@PathVariable Long pedidoId, @ModelAttribute SolicitacaoTrocaForm formulario,
                            HttpSession sessao, HttpServletRequest request, RedirectAttributes flash) {
        // Intervenção RF0041: autoriza a compra pela sessão antes de encaminhar as quantidades ao serviço.
        PedidoCompra pedido = compras.pedido(pedidoId, carrinhoId(sessao));
        String responsavel = request.getUserPrincipal() == null
                ? "operador-local/" + System.getProperty("user.name", "nao-identificado") : request.getUserPrincipal().getName();
        trocas.solicitar(pedidoId, pedido.getCliente().getId(), formulario.getQuantidades(), formulario.getChaveSolicitacao(), responsavel);
        flash.addFlashAttribute("sucesso", "Solicitação de troca registrada. Acompanhe seus pedidos e notificações.");
        return "redirect:/minhas-compras";
    }

    @ExceptionHandler({IllegalArgumentException.class, IllegalStateException.class, BindException.class, DataAccessException.class})
    public String erro(Exception erro, HttpSession sessao, RedirectAttributes flash) {
        // Intervenção: falhas de formato/concorrência não expõem SQL nem simulam uma troca concluída.
        flash.addFlashAttribute("erroTroca", erro instanceof DataAccessException ? "Não foi possível registrar a troca agora. Atualize a página e tente novamente."
                : erro instanceof BindException ? "Confira as quantidades informadas para a troca." : erro.getMessage());
        return sessao.getAttribute("carrinhoCompraId") == null ? "redirect:/livros" : "redirect:/minhas-compras";
    }
}
