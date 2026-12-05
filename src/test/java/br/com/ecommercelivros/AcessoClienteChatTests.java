package br.com.ecommercelivros;
import br.com.ecommercelivros.model.Cliente;
import br.com.ecommercelivros.repository.ClienteRepository;
import br.com.ecommercelivros.service.*;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.mock.web.*;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.mockito.Mockito.*;
import static org.junit.jupiter.api.Assertions.*;

// RNF0044: verifica identidade, senha, inatividade e isolamento sem modificar clientes do PostgreSQL.
@SpringBootTest @AutoConfigureMockMvc @ActiveProfiles("e2e") @Transactional
class AcessoClienteChatTests {
    @Autowired AcessoClienteChat acesso;@Autowired ClienteRepository clientes;@Autowired ProtecaoDados protecao;
    @Autowired MockMvc mvc;
    // A identidade administrativa é simulada só neste teste de autorização; nenhuma resposta de IA é simulada.
    @MockitoBean AcessoAdministrador administrador;
    Cliente cliente;
    @BeforeEach void preparar(){
        cliente=new Cliente();cliente.setNome("Autenticação de teste");cliente.setCpf("90000000001");
        cliente.setEmail("autenticacao-chat@exemplo.com");cliente.setSenha(protecao.hash("SenhaChat@2026"));
        cliente=clientes.saveAndFlush(cliente);
    }
    @Test void seletorDeCarrinhoNaoCriaIdentidade(){
        var s=new MockHttpSession();s.setAttribute("carrinhoCompraId","qualquer-carrinho");assertNull(acesso.id(s));
    }
    @Test void senhaCorretaCriaIdentidadeEDesligaNoLogout(){
        var r=new MockHttpServletRequest();r.getSession().setAttribute("chatbotCsrf","anterior");
        assertTrue(acesso.entrar(cliente.getEmail(),"SenhaChat@2026",r));
        assertEquals(cliente.getId(),acesso.id(r.getSession()));assertNull(r.getSession().getAttribute("chatbotCsrf"));
        acesso.sair(r.getSession());assertNull(acesso.id(r.getSession()));
    }
    @Test void senhaErradaEClienteInativoNaoEntram(){
        var r=new MockHttpServletRequest();assertFalse(acesso.entrar(cliente.getEmail(),"errada",r));
        cliente.setAtivo(false);clientes.flush();assertFalse(acesso.entrar(cliente.getEmail(),"SenhaChat@2026",r));
        assertNull(acesso.id(r.getSession()));
    }
    @Test void identificadorForjadoNaoAutentica(){
        var s=new MockHttpSession();s.setAttribute(AcessoClienteChat.class.getName()+".identidade",cliente.getId());
        assertNull(acesso.id(s));
    }
    @Test void acessoDiretoAnonimoNaoPermiteGerarResposta() throws Exception {
        mvc.perform(get("/chatbot")).andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/chatbot/acesso"));
        mvc.perform(post("/chatbot/mensagem").param("pergunta","Olá")).andExpect(status().isUnauthorized());
    }
    @Test void administradorNaoUsaChatDeCliente() throws Exception {
        when(administrador.usuario(any())).thenReturn("administrador-de-teste");
        mvc.perform(get("/chatbot")).andExpect(status().isForbidden());
        mvc.perform(post("/chatbot/mensagem").param("pergunta","Olá")).andExpect(status().isForbidden());
    }
    @Test void loginSemCsrfNaoCriaIdentidade() throws Exception {
        mvc.perform(post("/chatbot/acesso").param("email",cliente.getEmail()).param("senha","SenhaChat@2026"))
            .andExpect(status().isForbidden());
    }
    @Test void erroDePreferenciasPermaneceNoChatSemExigirCarrinho() throws Exception {
        var r=new MockHttpServletRequest();r.getSession();
        assertTrue(acesso.entrar(cliente.getEmail(),"SenhaChat@2026",r));
        var s=(MockHttpSession)r.getSession();
        mvc.perform(get("/chatbot").session(s)).andExpect(status().isOk());
        mvc.perform(post("/chatbot/preferencias").session(s).param("_csrf",s.getAttribute("chatbotCsrf").toString())
            .param("categorias","Categoria que não existe"))
            .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/chatbot"));
        assertEquals(cliente.getId(),acesso.id(s));assertNull(s.getAttribute("carrinhoCompraId"));
    }
    // RF0033/RNF0044: login HTTP vincula compras ao mesmo cliente e impede trocar o dono por formulário.
    @Test void loginHttpVinculaCarrinhoAoClienteELogoutRemoveVinculo() throws Exception {
        var s=new MockHttpSession();
        mvc.perform(get("/chatbot/acesso").session(s)).andExpect(status().isOk());
        mvc.perform(post("/chatbot/acesso").session(s)
            .param("_csrf",s.getAttribute("loginChatCsrf").toString())
            .param("email",cliente.getEmail()).param("senha","SenhaChat@2026"))
            .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/livros"));
        assertEquals(cliente.getId(),acesso.id(s));
        assertNotNull(s.getAttribute("carrinhoCompraId"));
        mvc.perform(get("/livros").session(s)).andExpect(status().isOk())
            .andExpect(model().attribute("clienteAutenticadoId",cliente.getId()));
        mvc.perform(post("/compra/cliente").session(s).param("clienteId",Long.toString(cliente.getId()+10000)))
            .andExpect(status().isForbidden());
        acesso.sair(s);assertNull(s.getAttribute("carrinhoCompraId"));assertNull(acesso.id(s));
    }
}
