package br.com.ecommercelivros.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import java.time.*;
import java.util.concurrent.atomic.AtomicReference;

/** Intervenção RN0044: o servidor determina o prazo; somente o perfil exclusivo de testes permite avançar o relógio. */
@Configuration
public class RelogioReservaConfig {
    @Bean
    @Profile("!reservas-e2e | !e2e")
    public Clock relogioReserva() { return Clock.systemDefaultZone(); }

    @Bean
    @Profile("reservas-e2e & e2e")
    public RelogioControlado relogioReservaControlado() { return new RelogioControlado(); }

    // Intervenção: relógio congelado torna reproduzíveis os limites de 5/30 minutos sem aguardar meia hora por teste.
    public static class RelogioControlado extends Clock {
        // Intervenção: precisão em milissegundos permanece exata após persistir, evitando arredondamento nas fronteiras dos testes.
        private final AtomicReference<Instant> instante = new AtomicReference<>(Instant.now().truncatedTo(java.time.temporal.ChronoUnit.MILLIS));
        @Override public ZoneId getZone() { return ZoneId.systemDefault(); }
        @Override public Clock withZone(ZoneId zone) { return Clock.fixed(instant(), zone); }
        @Override public Instant instant() { return instante.get(); }
        public void avancar(long segundos) {
            if (segundos < 0 || segundos > 86400) throw new IllegalArgumentException("Avance de 0 a 86400 segundos por vez.");
            instante.updateAndGet(atual -> atual.plusSeconds(segundos));
        }
    }
}
