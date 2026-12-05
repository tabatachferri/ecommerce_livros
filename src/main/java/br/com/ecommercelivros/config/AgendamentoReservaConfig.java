package br.com.ecommercelivros.config;

import br.com.ecommercelivros.service.ReservaCarrinhoService;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.annotation.Scheduled;

/** Intervenção RN0044: verifica prazos no servidor mesmo quando o usuário não mantém o carrinho aberto. */
@Configuration
@EnableScheduling
@ConditionalOnProperty(name="livraria.carrinho.agendamento-habilitado", havingValue="true", matchIfMissing=true)
public class AgendamentoReservaConfig {
    private final ReservaCarrinhoService reservas;

    public AgendamentoReservaConfig(ReservaCarrinhoService reservas) { this.reservas = reservas; }

    // Intervenção: o bean de serviço recebe a chamada externa para abrir sua transação antes de obter a trava global.
    @Scheduled(fixedDelayString="${livraria.carrinho.intervalo-revisao-ms:1000}")
    public void revisarReservas() { reservas.processarPendentes(); }
}
