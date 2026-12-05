package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.AcessoAdministrador;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.ResponseStatus;

/** Intervenção: disponibiliza a identidade verificada e o token para os formulários de despacho, entrega e saída. */
// Intervenção: restringe o modelo administrativo às telas que o usam, evitando tokens nas URLs dos redirecionamentos antigos.
// Intervenção: as telas de troca recebem a identidade e o CSRF já usados na administração, inclusive nos erros HTTP 403.
// Intervenção RF0055: retorna 403 também no gráfico, preservando o tratamento da identidade administrativa.
@ControllerAdvice(assignableTypes = {AcessoAdministradorController.class, AdminPedidoController.class, AdminTrocaController.class, AdminController.class, AdminGraficoController.class})
public class AcessoAdministradorAdvice {
    private final AcessoAdministrador acesso;

    public AcessoAdministradorAdvice(AcessoAdministrador acesso) { this.acesso = acesso; }

    @ModelAttribute
    public void contexto(HttpServletRequest request, Model model) {
        model.addAttribute("adminUsuario", acesso.usuario(request));
        model.addAttribute("adminCsrf", acesso.token(request));
        model.addAttribute("adminConfigurado", acesso.configurado());
    }

    // Intervenção: tentativa sem autorização mantém HTTP 403 e apresenta orientação, sem expor detalhes internos.
    @ExceptionHandler(AcessoAdministrador.AcessoNegado.class)
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public String negado(AcessoAdministrador.AcessoNegado exception, HttpServletRequest request, Model model) {
        contexto(request, model);
        model.addAttribute("erroAcesso", exception.getMessage());
        return "admin-acesso";
    }
}
