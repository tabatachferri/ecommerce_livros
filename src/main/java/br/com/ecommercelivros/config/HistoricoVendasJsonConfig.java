package br.com.ecommercelivros.config;

import br.com.ecommercelivros.service.HistoricoVendasService;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import tools.jackson.databind.ObjectWriter;
import tools.jackson.databind.json.JsonMapper;
import java.math.BigDecimal;
import java.util.Map;
import java.util.stream.Stream;

/** Intervenção RNF0011: prepara os conversores dos DTOs durante a inicialização,
 * sem consultar pedidos, fabricar vendas ou manter respostas antigas em cache. */
@Configuration(proxyBeanMethods=false)
public class HistoricoVendasJsonConfig {
    @Bean
    ObjectWriter historicoVendasJsonWriter(JsonMapper mapper) {
        // Intervenção: aquece apenas metadados de serialização; cada consulta continua buscando valores atuais no banco.
        mapper.writerFor(HistoricoVendasService.Serie.class);
        ObjectWriter writer=mapper.writerFor(HistoricoVendasService.Resultado.class);
        // Intervenção RNF0011: writerFor prepara metadados, mas a primeira escrita ainda inicializa codecs de coleções.
        // Materializa os codecs com um descritor sem vendas, descartado localmente; nenhuma consulta ou resposta real é armazenada.
        var descritor=new HistoricoVendasService.Serie("",Stream.of(BigDecimal.ZERO).toList());
        writer.writeValueAsString(new HistoricoVendasService.Resultado(Stream.of("").toList(),Stream.of(descritor).toList()));
        mapper.writerFor(Map.class).writeValueAsString(Map.of("erro",""));
        return writer;
    }
}
