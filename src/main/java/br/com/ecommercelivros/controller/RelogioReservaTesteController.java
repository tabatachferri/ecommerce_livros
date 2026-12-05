package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.config.RelogioReservaConfig.RelogioControlado;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

/** Intervenção: apoio temporal dos testes, sem acesso a estoque, pedidos ou resultados simulados de reserva. */
@RestController
@Profile("reservas-e2e & e2e")
@RequestMapping("/__testes/relogio")
public class RelogioReservaTesteController {
    private final RelogioControlado relogio;
    public RelogioReservaTesteController(RelogioControlado relogio, Environment ambiente) {
        // Intervenção: uma combinação manual de perfis também precisa manter o controle temporal fora de bases em arquivo.
        String banco=ambiente.getProperty("spring.datasource.url", "");
        if(!banco.startsWith("jdbc:h2:mem:")) throw new IllegalStateException("O relógio de testes exige banco H2 em memória.");
        this.relogio = relogio;
    }
    public record Avanco(long segundos) { }
    @PostMapping("/avancar")
    public Map<String, String> avancar(@RequestBody Avanco avanco) {
        // Intervenção: altera apenas o tempo; os serviços e o agendador continuam decidindo as expirações reais.
        relogio.avancar(avanco.segundos());
        return agora();
    }
    @GetMapping
    public Map<String, String> agora() { return Map.of("agora", relogio.instant().toString()); }
}
