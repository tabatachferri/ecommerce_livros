package br.com.ecommercelivros.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class PagamentoController {

    @GetMapping("/pagamento")
    public String pagamento() {
        // Intervenção RF0036: antiga página estática leva ao checkout funcional.
        return "redirect:/checkout";
    }
}
