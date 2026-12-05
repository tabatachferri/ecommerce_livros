package br.com.ecommercelivros;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class EcommerceLivrosApplication {

    public static void main(String[] args) {
        var contexto = SpringApplication.run(EcommerceLivrosApplication.class, args);
        // Intervenção RF0055: o comando explícito de carga fecha a conexão após confirmar a transação;
        // a inicialização comum continua executando o servidor normalmente.
        // RNF0044: cargas e exportação locais também encerram o contexto após concluir a tarefa.
        if (java.util.Arrays.stream(contexto.getEnvironment().getActiveProfiles())
                .anyMatch(p -> java.util.Set.of("carga-grafico", "carga-chatbot", "exportar-chatbot-local").contains(p))) {
            contexto.close();
        }
    }
}
