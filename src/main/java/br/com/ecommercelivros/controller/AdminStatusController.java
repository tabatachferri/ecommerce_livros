package br.com.ecommercelivros.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class AdminStatusController {

    @GetMapping("/admin/status")
    public String status() {
        // Intervenção RF0039/RF0040: as mudanças seguem as transições permitidas nos pedidos reais.
        return "redirect:/admin/pedidos";
    }
}
