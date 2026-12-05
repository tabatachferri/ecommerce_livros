package br.com.ecommercelivros.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class CadastroController {

    // Intervenção: cadastro validado pertence ao ClienteController; preserva acesso legado.
    @GetMapping("/cadastro/legado")
    public String cadastro() {
        return "redirect:/cadastro";
    }
}
