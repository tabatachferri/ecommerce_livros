package br.com.ecommercelivros.service;
import br.com.ecommercelivros.repository.ClienteRepository;
import jakarta.servlet.http.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

// RNF0044: somente credenciais de cliente ativo criam a identidade do chat; seletor de carrinho não autentica.
@Service
public class AcessoClienteChat {
    private static final String CHAVE=AcessoClienteChat.class.getName()+".identidade";
    private record Identidade(Long clienteId){}
    private final ClienteRepository clientes; private final ProtecaoDados protecao;
    public AcessoClienteChat(ClienteRepository clientes,ProtecaoDados protecao){this.clientes=clientes;this.protecao=protecao;}
    public Long id(HttpSession session){var valor=session.getAttribute(CHAVE);return valor instanceof Identidade i?i.clienteId():null;}
    @Transactional(readOnly=true)
    public boolean entrar(String email,String senha,HttpServletRequest request){
        if(email==null||senha==null||email.length()>255||senha.length()>1024)return false;
        var cliente=clientes.findAll().stream().filter(c->c.isAtivo()&&email.trim().equalsIgnoreCase(c.getEmail())).findFirst().orElse(null);
        if(cliente==null||!protecao.confere(senha,cliente.getSenha()))return false;
        request.changeSessionId();request.getSession().setAttribute(CHAVE,new Identidade(cliente.getId()));
        // Gira também o CSRF do chat ao mudar a identidade; não reaproveita contexto de outro cliente.
        request.getSession().removeAttribute("chatbotCsrf");return true;
    }
    // RF0033/RNF0044: sair remove também o vínculo de compras, sem apagar pedidos nem cadastros.
    public void sair(HttpSession session){session.removeAttribute(CHAVE);session.removeAttribute("chatbotCsrf");session.removeAttribute("carrinhoCompraId");session.removeAttribute("retomarCheckout");}
}
