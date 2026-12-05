package br.com.ecommercelivros.config;

import jakarta.persistence.EntityManagerFactory;
import org.springframework.context.annotation.Configuration;
import org.springframework.orm.jpa.support.OpenEntityManagerInViewInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

// Intervenção RNF0011: evita abrir contexto JPA no gráfico,
// cuja consulta é executada diretamente por JDBC.
@Configuration
public class ConfiguracaoJpaDasTelas implements WebMvcConfigurer {

    private final EntityManagerFactory entityManagerFactory;

    public ConfiguracaoJpaDasTelas(
            EntityManagerFactory entityManagerFactory) {
        this.entityManagerFactory = entityManagerFactory;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // Preserva o contexto JPA nas demais telas, que podem
        // acessar relacionamentos durante a montagem do HTML.
        var interceptor = new OpenEntityManagerInViewInterceptor();
        interceptor.setEntityManagerFactory(entityManagerFactory);

        // O gráfico não precisa desse contexto para sua consulta JDBC.
        registry.addWebRequestInterceptor(interceptor)
                .addPathPatterns("/**")
                .excludePathPatterns(
                        "/admin/grafico",
                        "/admin/grafico/**");
    }
}