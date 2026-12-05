package br.com.ecommercelivros.config;

import br.com.ecommercelivros.service.ExportacaoTreinamentoChatService;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import org.springframework.boot.*;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import tools.jackson.databind.json.JsonMapper;

// RNF0044: exportação local explícita sem servidor HTTP; não cria endpoint público nem envia dados à nuvem.
@Component @Profile("exportar-chatbot-local") @org.springframework.core.annotation.Order(100)
public class ExportarChatbotLocal implements ApplicationRunner {
    private final ExportacaoTreinamentoChatService exportacao; private final JsonMapper json; private final Environment env;
    public ExportarChatbotLocal(ExportacaoTreinamentoChatService exportacao,JsonMapper json,Environment env){this.exportacao=exportacao;this.json=json;this.env=env;}
    @Override public void run(ApplicationArguments args) throws Exception {
        if(!"none".equals(env.getProperty("spring.main.web-application-type")))
            throw new IllegalStateException("Exportação local exige execução sem servidor web.");
        Path destino=Path.of(env.getRequiredProperty("livraria.exportacao.arquivo")).toAbsolutePath();
        Files.createDirectories(destino.getParent());
        Files.writeString(destino,json.writerWithDefaultPrettyPrinter().writeValueAsString(exportacao.exportar()),StandardCharsets.UTF_8);
        System.out.println("EXPORTACAO_CHATBOT: "+destino);
    }
}
