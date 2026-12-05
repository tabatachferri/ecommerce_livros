package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.AcessoAdministrador;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/** Intervenção RF0039/RF0040: acesso administrativo mínimo para os eventos posteriores à aprovação. */
@Controller
public class AcessoAdministradorController {
    private final AcessoAdministrador acesso;

    public AcessoAdministradorController(AcessoAdministrador acesso) { this.acesso = acesso; }

    @GetMapping("/admin/acesso")
    public String formulario() { return "admin-acesso"; }

    @PostMapping("/admin/acesso")
    public String entrar(@RequestParam(defaultValue = "") String usuario,
                         @RequestParam(defaultValue = "") String senha,
                         HttpServletRequest request, HttpServletResponse response, Model model,
                         RedirectAttributes redirecionamento) {
        // Intervenção: protege também o login contra envio por outro site; a senha nunca retorna ao modelo ou ao flash.
        if (!acesso.tokenValido(request))
            throw new AcessoAdministrador.AcessoNegado("Abra o formulário de acesso novamente antes de entrar.");
        // Intervenção: modelo de redirecionamento próprio impede que o token do formulário seja anexado à URL.
        if (acesso.autenticar(usuario, senha, request)) return "redirect:/admin/pedidos";
        response.setStatus(HttpStatus.UNAUTHORIZED.value());
        model.addAttribute("erroAcesso", "Não foi possível entrar. Confira as credenciais administrativas.");
        return "admin-acesso";
    }

    @PostMapping("/admin/sair")
    public String sair(HttpServletRequest request, RedirectAttributes redirecionamento) {
        // Intervenção: o interceptor exige administrador e CSRF antes de invalidar a sessão.
        acesso.sair(request);
        return "redirect:/admin/acesso";
    }
}
