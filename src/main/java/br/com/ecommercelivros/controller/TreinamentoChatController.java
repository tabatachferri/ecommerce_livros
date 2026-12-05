package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.ExportacaoTreinamentoChatService;
import br.com.ecommercelivros.service.AcessoAdministrador;
import java.nio.charset.StandardCharsets;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import tools.jackson.databind.json.JsonMapper;

// RNF0044: preparação administrativa dos dados de treinamento; não cria outro canal de atendimento ao cliente.
@RestController
public class TreinamentoChatController {
    private final ExportacaoTreinamentoChatService exportacao;
    private final JsonMapper json;
    public TreinamentoChatController(ExportacaoTreinamentoChatService exportacao,JsonMapper json) {
        this.exportacao=exportacao;this.json=json;
    }

    @GetMapping("/admin/chatbot/dados-treinamento")
    public ResponseEntity<byte[]> baixar() {
        try {
            byte[] dados=json.writerWithDefaultPrettyPrinter().writeValueAsString(exportacao.exportar()).getBytes(StandardCharsets.UTF_8);
            return ResponseEntity.ok().contentType(MediaType.APPLICATION_JSON).cacheControl(CacheControl.noStore())
                .header(HttpHeaders.CONTENT_DISPOSITION,"attachment; filename=\"dados-treinamento-chatbot.json\"").body(dados);
        } catch(IllegalStateException ex) {
            // Intervenção: falta de massa é explicada antes de treinar, sem fabricar vendas ou avaliações.
            return ResponseEntity.badRequest().contentType(MediaType.TEXT_PLAIN)
                .body(ex.getMessage().getBytes(StandardCharsets.UTF_8));
        }
    }

    // Intervenção: a recusa do interceptor permanece HTTP 403 também neste endpoint JSON.
    @ExceptionHandler(AcessoAdministrador.AcessoNegado.class)
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public java.util.Map<String,String> negado(AcessoAdministrador.AcessoNegado erro) {
        return java.util.Map.of("erro",erro.getMessage());
    }
}
