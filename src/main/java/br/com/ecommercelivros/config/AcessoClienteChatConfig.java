package br.com.ecommercelivros.config;
import br.com.ecommercelivros.service.*;
import jakarta.servlet.http.*;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.*;
import org.springframework.web.servlet.config.annotation.*;

// RNF0044: bloqueia acesso direto e comandos sem cliente autenticado, independentemente do carrinho selecionado.
@Configuration
public class AcessoClienteChatConfig implements WebMvcConfigurer {
    private final AcessoClienteChat clientes;private final AcessoAdministrador administradores;
    public AcessoClienteChatConfig(AcessoClienteChat clientes,AcessoAdministrador administradores){this.clientes=clientes;this.administradores=administradores;}
    @Override public void addInterceptors(InterceptorRegistry registro){
        registro.addInterceptor(new HandlerInterceptor(){
            @Override public boolean preHandle(HttpServletRequest req,HttpServletResponse res,Object handler)throws Exception{
                if(administradores.usuario(req)!=null){res.sendError(403,"O chatbot é de uso do perfil cliente. Saia do acesso administrativo.");return false;}
                if(clientes.id(req.getSession())==null){
                    if("GET".equals(req.getMethod()))res.sendRedirect("/chatbot/acesso");else res.sendError(401,"Entre como cliente antes de usar o chatbot.");
                    return false;
                }
                return true;
            }
        }).addPathPatterns("/chatbot","/chatbot/**").excludePathPatterns("/chatbot/acesso");
    }
}
