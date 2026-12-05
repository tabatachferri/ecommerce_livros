package br.com.ecommercelivros.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class LoginController {

    @GetMapping("/login")
    public String login() {
        // RF0033/RNF0044: o endereço legado deixa de renderizar o catálogo estático como se fosse login.
        return "redirect:/chatbot/acesso";
    }
}