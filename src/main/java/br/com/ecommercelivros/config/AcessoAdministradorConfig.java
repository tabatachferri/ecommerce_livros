package br.com.ecommercelivros.config;

import br.com.ecommercelivros.service.AcessoAdministrador;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/** Intervenção RF0039/RF0040: protege os comandos de despacho e entrega, inclusive envios diretos por HTTP. */
@Configuration
public class AcessoAdministradorConfig implements WebMvcConfigurer {
    private final AcessoAdministrador acesso;

    public AcessoAdministradorConfig(AcessoAdministrador acesso) { this.acesso = acesso; }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // Intervenção RF0055: protege a página e o endpoint do gráfico com a identidade administrativa real.
        // Intervenção RF0042/RF0044: consultas e comandos de trocas também exigem identidade administrativa.
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
                if (acesso.usuario(request) == null)
                    throw new AcessoAdministrador.AcessoNegado("Entre com uma conta administrativa para acessar pedidos, trocas e histórico de vendas.");
                // Intervenção: consulta GET exige identidade; a confirmação CSRF é exigida nas operações de escrita.
                if (!"GET".equals(request.getMethod()) && !"HEAD".equals(request.getMethod()) && !acesso.tokenValido(request))
                    throw new AcessoAdministrador.AcessoNegado("A confirmação de segurança expirou ou é inválida. Abra a página novamente e tente outra vez.");
                return true;
            }
        // Intervenção RNF0044: dados de vários clientes para treinamento exigem sessão administrativa no servidor.
        }).addPathPatterns("/admin/pedidos/*/despachar", "/admin/pedidos/*/confirmar-entrega", "/admin/trocas", "/admin/trocas/**", "/admin/grafico", "/admin/grafico/**", "/admin/chatbot", "/admin/chatbot/**", "/admin/sair");
    }
}
