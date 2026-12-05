package br.com.ecommercelivros.controller;
import br.com.ecommercelivros.service.*;
import jakarta.servlet.http.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.UUID;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;

// RNF0044: login usa o hash já cadastrado; não modifica senhas, vendas ou preferências existentes.
@Controller
public class AcessoClienteChatController {
    private final AcessoClienteChat acesso;private final AcessoAdministrador admin;
    private final CompraService compras;
    private final br.com.ecommercelivros.repository.CarrinhoCompraRepository carrinhos;
    public AcessoClienteChatController(AcessoClienteChat acesso,AcessoAdministrador admin,CompraService compras,br.com.ecommercelivros.repository.CarrinhoCompraRepository carrinhos){
        this.acesso=acesso;this.admin=admin;this.compras=compras;this.carrinhos=carrinhos;}
    @GetMapping("/chatbot/acesso") public String pagina(HttpSession s,Model m){
        if(s.getAttribute("loginChatCsrf")==null)s.setAttribute("loginChatCsrf",UUID.randomUUID().toString());
        m.addAttribute("csrf",s.getAttribute("loginChatCsrf"));return "chatbot-acesso";
    }
    @PostMapping("/chatbot/acesso") public String entrar(@RequestParam String email,@RequestParam String senha,
            @RequestParam(defaultValue="")String _csrf,HttpServletRequest req,RedirectAttributes flash){
        var esperado=req.getSession().getAttribute("loginChatCsrf");
        if(esperado==null||!MessageDigest.isEqual(esperado.toString().getBytes(StandardCharsets.UTF_8),_csrf.getBytes(StandardCharsets.UTF_8)))
            throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Abra novamente o acesso do cliente.");
        if(admin.usuario(req)!=null){flash.addFlashAttribute("erro","Saia do acesso administrativo antes de entrar como cliente.");return "redirect:/chatbot/acesso";}
        if(!acesso.entrar(email,senha,req)){flash.addFlashAttribute("erro","E-mail ou senha inválidos, ou cliente inativo.");return "redirect:/chatbot/acesso";}
        // RF0033/RNF0044: a mesma identidade autenticada é usada nas compras e nas recomendações.
        Long clienteId=acesso.id(req.getSession());
        Object anterior=req.getSession().getAttribute("carrinhoCompraId");
        var carrinho=anterior==null?null:carrinhos.findById(anterior.toString()).orElse(null);
        // RF0031/RF0033: preserva itens do visitante ao entrar; não transfere carrinho de outra pessoa.
        if(carrinho!=null&&!carrinho.isFinalizado()&&carrinho.getCliente()==null)
            carrinho=compras.identificarVisitante(carrinho.getId(),clienteId,"cliente-autenticado/"+clienteId);
        else if(carrinho==null||carrinho.isFinalizado()||carrinho.getCliente()==null||!clienteId.equals(carrinho.getCliente().getId()))
            carrinho=compras.abrir(clienteId,"cliente-autenticado/"+clienteId);
        req.getSession().setAttribute("carrinhoCompraId",carrinho.getId());
        // Navegação: só uma tentativa prévia de finalização retoma checkout; login comum abre catálogo.
        boolean retomar=Boolean.TRUE.equals(req.getSession().getAttribute("retomarCheckout"));
        req.getSession().removeAttribute("retomarCheckout");req.getSession().removeAttribute("loginChatCsrf");
        return retomar?"redirect:/checkout":"redirect:/livros";
    }
    @PostMapping("/chatbot/sair") public String sair(HttpSession s,@RequestParam(defaultValue="")String _csrf){
        var esperado=s.getAttribute("chatbotCsrf");
        if(esperado==null||!MessageDigest.isEqual(esperado.toString().getBytes(StandardCharsets.UTF_8),_csrf.getBytes(StandardCharsets.UTF_8)))
            throw new ResponseStatusException(HttpStatus.FORBIDDEN);
        acesso.sair(s);return "redirect:/chatbot/acesso";
    }
}
