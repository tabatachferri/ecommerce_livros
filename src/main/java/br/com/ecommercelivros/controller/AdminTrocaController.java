package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.AcessoAdministrador;
import br.com.ecommercelivros.service.TrocaService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/** Intervenção RF0042–RF0045/RF0054: ações reais de troca, restritas ao administrador identificado. */
@Controller
public class AdminTrocaController {
    private final TrocaService trocas;
    private final AcessoAdministrador acesso;
    public AdminTrocaController(TrocaService trocas, AcessoAdministrador acesso) { this.trocas = trocas; this.acesso = acesso; }
    @GetMapping("/admin/trocas")
    public String listar(Model modelo) { modelo.addAttribute("trocas", trocas.listar()); return "admin-trocas"; }
    @PostMapping("/admin/trocas/{id}/autorizar")
    public String autorizar(@PathVariable Long id, HttpServletRequest request, RedirectAttributes flash) {
        // Intervenção RN0046: a autorização e sua notificação são confirmadas juntas pelo serviço.
        trocas.autorizar(id, acesso.usuario(request));
        flash.addFlashAttribute("sucesso", "Troca autorizada. A notificação está disponível para o cliente.");
        return "redirect:/admin/trocas";
    }
    @PostMapping("/admin/trocas/{id}/receber")
    public String receber(@PathVariable Long id, @RequestParam(required=false) Boolean retornarEstoque,
                          HttpServletRequest request, RedirectAttributes flash) {
        // Intervenção RF0044: a decisão deve ser explícita; omissão não equivale a uma autorização de reentrada.
        if (retornarEstoque == null) throw new IllegalArgumentException("Informe se os livros recebidos devem retornar ao estoque.");
        trocas.receber(id, retornarEstoque, acesso.usuario(request));
        flash.addFlashAttribute("sucesso", "Recebimento registrado e cupom de troca disponibilizado para o cliente.");
        return "redirect:/admin/trocas";
    }
    @ExceptionHandler({IllegalArgumentException.class, IllegalStateException.class, DataAccessException.class})
    public String erro(Exception erro, RedirectAttributes flash) {
        // Intervenção: falhas não devem apresentar recebimento concluído nem detalhes internos do banco.
        flash.addFlashAttribute("erroTroca", erro instanceof DataAccessException
                ? "Não foi possível concluir a operação agora. Atualize as trocas e tente novamente." : erro.getMessage());
        return "redirect:/admin/trocas";
    }
}
