package br.com.ecommercelivros.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class AdminClienteController {

    @GetMapping("/admin/clientes")
    public String clientes() {
        // Intervenção: consulta usa clientes persistidos, substituindo a tabela fictícia.
        return "redirect:/clientes";
    }
}
