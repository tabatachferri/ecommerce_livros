package br.com.ecommercelivros.controller;
import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.service.ClienteService;
import jakarta.validation.Valid;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import jakarta.servlet.http.HttpServletRequest;
import java.util.Map;

/** Intervenção: CRUD com validação no servidor, mensagens claras e escritas somente via POST. */
@Controller
public class ClienteController {
    private final ClienteService service;
    private final org.springframework.core.env.Environment ambiente;
    public ClienteController(ClienteService service,org.springframework.core.env.Environment ambiente) { this.service = service;this.ambiente=ambiente; }

    // RF0024: todas as entradas administrativas compartilham dados reais e filtros.
    @GetMapping({"/clientes", "/clientes/alterar", "/clientes/inativar"})
    public String consultar(@RequestParam Map<String, String> filtros, Model model) {
        model.addAttribute("clientes", service.consultar(filtros)); model.addAttribute("filtros", filtros); return "clientes";
    }
    @GetMapping("/cadastro")
    public String cadastro(Model model) {
        // Intervenção: endereço inicial apenas no cadastro, sem validar endereço vazio na edição.
        ClienteForm form = new ClienteForm(); form.setEndereco(new EnderecoForm());
        model.addAttribute("form", form); model.addAttribute("edicao", false); return "cliente-form";
    }

    @PostMapping("/clientes/salvar")
    public String salvar(@Valid @ModelAttribute("form") ClienteForm form, BindingResult errors, Model model,
                         HttpServletRequest request, RedirectAttributes flash) {
        service.validar(form, null, errors);
        if (errors.hasErrors()) { limparSenhas(form); model.addAttribute("edicao", false); return "cliente-form"; }
        service.cadastrar(form, usuario(request));
        flash.addFlashAttribute("sucesso", "Cliente cadastrado com sucesso. Entre com seu e-mail e senha.");
        // RF0033/RNF0044: cadastro público segue para o catálogo; mantém o roteiro legado apenas no ambiente e2e.
        boolean legado=ambiente.acceptsProfiles(org.springframework.core.env.Profiles.of("e2e"))
            && !ambiente.getProperty("livraria.fluxo-cliente-integrado",Boolean.class,false);
        return legado?"redirect:/clientes":"redirect:/livros";
    }

    @GetMapping("/clientes/editar/{id}")
    public String editar(@PathVariable Long id, Model model) {
        model.addAttribute("form", service.formulario(id)); model.addAttribute("clienteId", id); model.addAttribute("edicao", true); return "cliente-form";
    }
    @PostMapping("/clientes/{id}/alterar")
    public String alterar(@PathVariable Long id, @Valid @ModelAttribute("form") ClienteForm form, BindingResult errors,
                          Model model, HttpServletRequest request, RedirectAttributes flash) {
        service.buscar(id); service.validar(form, id, errors);
        if (errors.hasErrors()) { limparSenhas(form); model.addAttribute("clienteId", id); model.addAttribute("edicao", true); return "cliente-form"; }
        service.alterar(id, form, usuario(request)); flash.addFlashAttribute("sucesso", "Cliente alterado com sucesso."); return "redirect:/clientes";
    }

    // RF0023: GET não muda estado; inativação preserva cadastro e histórico.
    @PostMapping("/clientes/inativar/{id}")
    public String inativar(@PathVariable Long id, HttpServletRequest request, RedirectAttributes flash) {
        service.status(id, false, usuario(request)); flash.addFlashAttribute("sucesso", "Cliente inativado. Cadastro e histórico preservados."); return "redirect:/clientes";
    }
    @PostMapping("/clientes/ativar/{id}")
    public String ativar(@PathVariable Long id, HttpServletRequest request, RedirectAttributes flash) {
        service.status(id, true, usuario(request)); flash.addFlashAttribute("sucesso", "Cliente reativado com sucesso."); return "redirect:/clientes";
    }

    @GetMapping("/clientes/{id}/senha")
    public String senha(@PathVariable Long id, Model model) {
        preparar(id, model); model.addAttribute("form", new SenhaForm()); return "cliente-senha";
    }
    @PostMapping("/clientes/{id}/senha")
    public String senhaSalvar(@PathVariable Long id, @ModelAttribute("form") SenhaForm form, BindingResult errors,
                             Model model, HttpServletRequest request, RedirectAttributes flash) {
        service.senha(id, form, errors, usuario(request));
        if (errors.hasErrors()) { form.setSenha(""); form.setSenhaAtual(""); form.setConfirmacaoSenha(""); preparar(id, model); return "cliente-senha"; }
        flash.addFlashAttribute("sucesso", "Senha alterada com sucesso."); return "redirect:/clientes";
    }

    @GetMapping("/clientes/{id}/enderecos")
    public String enderecos(@PathVariable Long id, @RequestParam(required = false) Long editar, Model model) {
        prepararEnderecos(id, editar, model); model.addAttribute("form", editar == null ? new EnderecoForm() : service.enderecoForm(id, editar)); return "cliente-enderecos";
    }
    @PostMapping("/clientes/{id}/enderecos")
    public String enderecoSalvar(@PathVariable Long id, @RequestParam(required = false) Long enderecoId,
                                @Valid @ModelAttribute("form") EnderecoForm form, BindingResult errors, Model model,
                                HttpServletRequest request, RedirectAttributes flash) {
        service.endereco(id, enderecoId, form, errors, usuario(request));
        if (errors.hasErrors()) { prepararEnderecos(id, enderecoId, model); return "cliente-enderecos"; }
        flash.addFlashAttribute("sucesso", "Endereço salvo com sucesso."); return "redirect:/clientes/" + id + "/enderecos";
    }

    @GetMapping("/clientes/{id}/cartoes")
    public String cartoes(@PathVariable Long id, Model model) { prepararCartoes(id, model); model.addAttribute("form", new CartaoForm()); return "cliente-cartoes"; }
    @PostMapping("/clientes/{id}/cartoes")
    public String cartaoSalvar(@PathVariable Long id, @Valid @ModelAttribute("form") CartaoForm form, BindingResult errors,
                              Model model, HttpServletRequest request, RedirectAttributes flash) {
        service.cartao(id, form, errors, usuario(request));
        if (errors.hasErrors()) { form.setNumero(""); form.setCodigoSeguranca(""); prepararCartoes(id, model); return "cliente-cartoes"; }
        flash.addFlashAttribute("sucesso", "Cartão cadastrado com sucesso."); return "redirect:/clientes/" + id + "/cartoes";
    }
    @PostMapping("/clientes/{id}/cartoes/{cartaoId}/preferencial")
    public String preferencial(@PathVariable Long id, @PathVariable Long cartaoId, HttpServletRequest request) {
        service.preferencial(id, cartaoId, usuario(request)); return "redirect:/clientes/" + id + "/cartoes";
    }

    // RF0025/RN0027: histórico real e ranking calculado; não inventa compras de demonstração.
    @GetMapping("/clientes/{id}/transacoes")
    public String transacoes(@PathVariable Long id, Model model) {
        preparar(id, model); model.addAttribute("transacoes", service.transacoes(id)); model.addAttribute("ranking", service.ranking(id)); return "cliente-transacoes";
    }
    @GetMapping("/clientes/{id}/historico")
    public String historico(@PathVariable Long id, Model model) {
        preparar(id, model); model.addAttribute("logs", service.logs(id)); return "cliente-historico";
    }

    private void preparar(Long id, Model model) { model.addAttribute("cliente", service.buscar(id)); }
    private void prepararEnderecos(Long id, Long enderecoId, Model model) {
        preparar(id, model); model.addAttribute("enderecos", service.enderecos(id)); model.addAttribute("enderecoId", enderecoId);
    }
    private void prepararCartoes(Long id, Model model) {
        preparar(id, model); model.addAttribute("cartoes", service.cartoes(id)); model.addAttribute("bandeiras", service.bandeiras());
    }
    private void limparSenhas(ClienteForm form) { form.setSenha(""); form.setConfirmacaoSenha(""); }
    // RNF0012: identidade autenticada quando disponível; em demonstração identifica a conta do SO.
    private String usuario(HttpServletRequest request) {
        return request.getUserPrincipal() == null ? "operador-local/" + System.getProperty("user.name", "nao-identificado") : request.getUserPrincipal().getName();
    }
}
