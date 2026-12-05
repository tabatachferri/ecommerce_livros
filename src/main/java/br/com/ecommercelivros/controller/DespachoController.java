package br.com.ecommercelivros.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class DespachoController {

    @GetMapping("/despacho")
    public String despacho() {
        // Intervenção RF0039: o endereço antigo encaminha ao despacho de pedidos persistidos, substituindo o protótipo.
        return "redirect:/admin/pedidos";
    }
}
