package br.com.ecommercelivros;
import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

// RF0031/RF0032/RF0033/RN0044: navegação real em base isolada, sem criar compras no PostgreSQL pessoal.
@SpringBootTest(properties="livraria.fluxo-cliente-integrado=true")
@AutoConfigureMockMvc @ActiveProfiles("e2e") @Transactional
class CarrinhoVisitanteTests {
    @Autowired MockMvc mvc;@Autowired CompraService service;
    @Autowired CarrinhoCompraRepository carrinhos;@Autowired PedidoCompraRepository pedidos;
    @Autowired ClienteRepository clientes;@Autowired AcessoClienteChat acesso;
    Livro livro;
    @BeforeEach void preparar(){
        LivroForm f=new LivroForm(); f.setTitulo("Livro financeiro"); f.setAutor("Autor"); f.setCategorias("Literatura, Educação"); f.setAno(2026);
        f.setEditora("Editora"); f.setEdicao("1"); f.setIsbn(java.util.UUID.randomUUID().toString()); f.setPaginas(100); f.setSinopse("Sinopse");
        f.setAltura(new BigDecimal("20")); f.setLargura(new BigDecimal("15")); f.setProfundidade(new BigDecimal("2")); f.setPeso(new BigDecimal("0.5"));
        f.setCodigoBarras("123456"); f.setGrupo("Padrao"); livro=service.cadastrarLivro(f,"teste");
        EntradaForm entrada=new EntradaForm(); entrada.setLivroId(livro.getId()); entrada.setQuantidade(20); entrada.setCusto(new BigDecimal("25.00"));
        entrada.setFornecedor("Distribuidora HF"); entrada.setDataEntrada(LocalDate.now()); service.entrada(entrada,"teste");
    }
    private MockHttpSession adicionar(int quantidade) throws Exception {
        var sessao=new MockHttpSession();
        mvc.perform(post("/carrinho/adicionar").session(sessao).param("livroId",livro.getId().toString()).param("quantidade",Integer.toString(quantidade)))
            .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/carrinho"));
        return sessao;
    }
    private CarrinhoCompra carrinho(MockHttpSession s){return service.carrinho(s.getAttribute("carrinhoCompraId").toString());}
    private void entrar(MockHttpSession s,String destino) throws Exception {
        mvc.perform(get("/chatbot/acesso").session(s)).andExpect(status().isOk());
        mvc.perform(post("/chatbot/acesso").session(s).param("_csrf",s.getAttribute("loginChatCsrf").toString())
            .param("email","historico@exemplo.com").param("senha","Historico@2026"))
            .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl(destino));
    }
    @Test void visitanteAdicionaEditaEEntraSemPerderItensOuRenovarPrazo() throws Exception {
        var s=adicionar(2);var c=carrinho(s);var id=c.getId();var prazo=c.getBloqueioAte();
        assertNull(c.getCliente());assertEquals(2,c.getItensAtivos().getFirst().getQuantidade());
        mvc.perform(get("/livros").session(s)).andExpect(status().isOk());
        mvc.perform(get("/carrinho").session(s)).andExpect(status().isOk());
        mvc.perform(post("/carrinho/quantidade").session(s).param("livroId",livro.getId().toString()).param("quantidade","3"))
            .andExpect(status().is3xxRedirection());
        mvc.perform(get("/checkout").session(s)).andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/chatbot/acesso"));
        entrar(s,"/checkout");c=carrinho(s);assertEquals(id,c.getId());assertEquals(acesso.id(s),c.getCliente().getId());
        assertEquals(3,c.getItensAtivos().getFirst().getQuantidade());assertEquals(prazo,c.getBloqueioAte());
        mvc.perform(get("/checkout").session(s)).andExpect(status().isOk());
    }
    @Test void visitanteNaoFinalizaNemSelecionaPagamentoPorPostDireto() throws Exception {
        var s=adicionar(1);long antes=pedidos.count();
        mvc.perform(post("/checkout/finalizar").session(s)).andExpect(status().isUnauthorized());
        mvc.perform(post("/checkout/endereco").session(s)).andExpect(status().isUnauthorized());
        assertEquals(antes,pedidos.count());assertThrows(IllegalArgumentException.class,()->service.finalizar(carrinho(s).getId(),"teste"));
    }
    @Test void sessoesDistintasMantemCarrinhosSeparadosEEstoqueCompartilhado() throws Exception {
        var a=adicionar(2);var b=adicionar(3);assertNotEquals(carrinho(a).getId(),carrinho(b).getId());
        assertEquals(2,carrinho(a).getItensAtivos().getFirst().getQuantidade());
        assertEquals(3,carrinho(b).getItensAtivos().getFirst().getQuantidade());
        mvc.perform(post("/carrinho/adicionar").session(b).param("livroId",livro.getId().toString()).param("quantidade","99"))
            .andExpect(flash().attributeExists("erro"));
        assertEquals(3,carrinho(b).getItensAtivos().getFirst().getQuantidade());
    }
    @Test void loginComReservaExpiradaNaoReativaItens() throws Exception {
        var s=adicionar(1);var c=carrinho(s);var vencido=java.time.LocalDateTime.now().minusDays(1);
        c.setBloqueioAte(vencido);carrinhos.flush();entrar(s,"/livros");c=carrinho(s);
        assertTrue(c.isExpirado());assertTrue(c.getItensAtivos().isEmpty());assertEquals(vencido,c.getBloqueioAte());
    }
    @Test void visitanteNaoAcessaHistoricoPessoalELoginNaoAssumeCarrinhoAlheio() throws Exception {
        var s=adicionar(1);mvc.perform(get("/minhas-compras").session(s))
            .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/chatbot/acesso"));
        entrar(s,"/livros");var outro=new Cliente();outro.setNome("Outro");outro.setCpf("90000000002");
        outro.setEmail("outro-visitante@exemplo.com");outro.setSenha("hash-sintetico");outro=clientes.saveAndFlush(outro);
        Long outroId=outro.getId();String id=carrinho(s).getId();
        assertThrows(IllegalArgumentException.class,()->service.identificarVisitante(id,outroId,"teste"));
        assertEquals(acesso.id(s),carrinho(s).getCliente().getId());
    }
}
