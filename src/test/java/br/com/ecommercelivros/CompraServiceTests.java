package br.com.ecommercelivros;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.LocalDate;
import static org.junit.jupiter.api.Assertions.*;

/** Intervenção: verifica persistência, atomicidade e cálculo financeiro além dos testes de interface. */
@SpringBootTest
@ActiveProfiles("e2e")
@Transactional
class CompraServiceTests {
    @Autowired CompraService service;
    @Autowired ClienteRepository clientes;
    @Autowired ClienteService clienteService;
    @Autowired PedidoCompraRepository pedidos;
    @Autowired LivroRepository livros;
    @Autowired LogOperacaoRepository logs;
    @Autowired EntityManager em;
    @Autowired CupomRepository cupons;
    private CarrinhoCompra carrinho;
    private Livro livro;

    @BeforeEach void preparar() {
        Cliente cliente=clientes.findAll().stream().filter(c->c.getEmail().equals("historico@exemplo.com")).findFirst().orElseThrow();
        // Intervenção: a base é criada pelos mesmos serviços validados usados nas telas.
        LivroForm f=new LivroForm(); f.setTitulo("Livro financeiro"); f.setAutor("Autor"); f.setCategorias("Literatura, Educação"); f.setAno(2026);
        f.setEditora("Editora"); f.setEdicao("1"); f.setIsbn(java.util.UUID.randomUUID().toString()); f.setPaginas(100); f.setSinopse("Sinopse");
        f.setAltura(new BigDecimal("20")); f.setLargura(new BigDecimal("15")); f.setProfundidade(new BigDecimal("2")); f.setPeso(new BigDecimal("0.5"));
        f.setCodigoBarras("123456"); f.setGrupo("Padrao"); livro=service.cadastrarLivro(f,"teste");
        EntradaForm entrada=new EntradaForm(); entrada.setLivroId(livro.getId()); entrada.setQuantidade(20); entrada.setCusto(new BigDecimal("25.00"));
        entrada.setFornecedor("Distribuidora HF"); entrada.setDataEntrada(LocalDate.now()); service.entrada(entrada,"teste");
        carrinho=service.abrir(cliente.getId(),"teste"); service.item(carrinho.getId(),livro.getId(),1,true,"teste");
        service.endereco(carrinho.getId(),clienteService.enderecos(cliente.getId()).getFirst().getId(),null,false,"teste");
    }
    private void cartao(String valor) {
        CartaoForm f=new CartaoForm(); f.setNumero("4111111111111111"); f.setNomeImpresso("Cliente"); f.setBandeira("Visa"); f.setCodigoSeguranca("123");
        service.cartao(carrinho.getId(),null,f,false,new BigDecimal(valor),"teste");
    }
    @Test void rf0038_persistePedidoESnapshotsSemBaixaEReenvioNaoDuplica() {
        cartao("40.00"); PedidoCompra p=service.finalizar(carrinho.getId(),"teste"); Long id=p.getId();
        em.flush(); em.clear(); p=pedidos.findById(id).orElseThrow();
        assertEquals("EM PROCESSAMENTO",p.getStatus()); assertEquals(new BigDecimal("40.00"),p.getTotal());
        assertEquals(1,p.getPagamentos().size()); assertEquals(1,p.getItens().size());
        assertEquals(20,livros.findById(livro.getId()).orElseThrow().getEstoque());
        assertEquals(id,service.finalizar(carrinho.getId(),"teste").getId());
        // RF0038: mudança posterior no catálogo/perfil não altera os dados históricos do pedido.
        livros.findById(livro.getId()).orElseThrow().setTitulo("Novo título");
        assertEquals("Livro financeiro",p.getItens().getFirst().getTitulo());
        assertEquals("Flores",p.getEndereco().getLogradouro());
    }
    @Test void rn0035_usaValorMaximoDosCuponsEPermiteSaldoAbaixoDeDez() {
        service.cupons(carrinho.getId(),"DEMO-T35-1","teste"); cartao("5.00");
        PedidoCompra p=service.finalizar(carrinho.getId(),"teste");
        assertEquals(new BigDecimal("35.00"),p.getValorCupons()); assertEquals(new BigDecimal("5.00"),p.getPagamentos().getFirst().getValor());
    }
    @Test void rn0036_geraDiferencaERejeitaCupomDesnecessario() {
        assertThrows(IllegalArgumentException.class,()->service.cupons(carrinho.getId(),"DEMO-T20-1,DEMO-T40-1,DEMO-T35-1","teste"));
        service.cupons(carrinho.getId(),"DEMO-T20-1,DEMO-T35-1","teste"); PedidoCompra p=service.finalizar(carrinho.getId(),"teste");
        assertEquals(new BigDecimal("15.00"),p.getCreditoGerado()); assertEquals(p.getCreditoGerado(),p.getCupomGerado().getValor());
        assertEquals(carrinho.getCliente().getId(),p.getCupomGerado().getCliente().getId());
    }
    @Test void rn0033_rejeitaDoisPromocionais() { assertThrows(IllegalArgumentException.class,()->service.cupons(carrinho.getId(),"DEMO-P3,DEMO-P5","teste")); }
    @Test void rn0034_rejeitaCartaoAbaixoDoMinimoSemCuponsSemCriarPedido() {
        cartao("5.00"); cartao("35.00"); long antes=pedidos.count();
        assertThrows(IllegalArgumentException.class,()->service.finalizar(carrinho.getId(),"teste")); assertEquals(antes,pedidos.count()); assertFalse(carrinho.isFinalizado());
    }
    // Entrega final: verifica a fronteira da exceção no servidor, sem depender de HTML.
    private void cupomParaSaldo(String saldo) {
        Cupom cupom=new Cupom();cupom.setCodigo("MINIMO-"+java.util.UUID.randomUUID());cupom.setTipo("TROCA");
        cupom.setCliente(carrinho.getCliente());cupom.setValor(new BigDecimal("40.00").subtract(new BigDecimal(saldo)));
        cupons.saveAndFlush(cupom);service.cupons(carrinho.getId(),cupom.getCodigo(),"teste");
    }
    @org.junit.jupiter.params.ParameterizedTest
    @org.junit.jupiter.params.provider.CsvSource({"35.00,9.00,26.00","20.00,9.99,10.01","10.00,5.00,5.00"})
    void saldoDeDezOuMaisComCupomNaoPermiteCartaoAbaixoDoMinimo(String saldo,String primeiro,String segundo) {
        cupomParaSaldo(saldo);cartao(primeiro);cartao(segundo);long antes=pedidos.count();
        var erro=assertThrows(IllegalArgumentException.class,()->service.finalizar(carrinho.getId(),"teste"));
        assertTrue(erro.getMessage().contains("Cada cartão deve pagar ao menos R$ 10,00"));
        assertEquals(antes,pedidos.count());assertFalse(carrinho.isFinalizado());
        assertEquals(20,livros.findById(livro.getId()).orElseThrow().getEstoque());
    }
    @org.junit.jupiter.params.ParameterizedTest
    @org.junit.jupiter.params.provider.ValueSource(strings={"0.01","5.00","9.99"})
    void saldoTotalAbaixoDeDezAposCupomPermitePagarExatamenteODebito(String saldo) {
        cupomParaSaldo(saldo);cartao(saldo);
        var pedido=service.finalizar(carrinho.getId(),"teste");
        assertEquals(new BigDecimal(saldo),pedido.getPagamentos().getFirst().getValor());
        assertEquals(new BigDecimal("40.00").subtract(new BigDecimal(saldo)),pedido.getValorCupons());
    }
    @Test void saldoExatamenteDezPermiteUmCartaoDeDez() {
        cupomParaSaldo("10.00");cartao("10.00");
        assertEquals(new BigDecimal("10.00"),service.finalizar(carrinho.getId(),"teste").getPagamentos().getFirst().getValor());
    }
    @Test void cupomQueCobreTudoNaoPermiteAdicionarCartao() {
        service.cupons(carrinho.getId(),"DEMO-T40-1","teste");cartao("0.01");
        assertThrows(IllegalArgumentException.class,()->service.finalizar(carrinho.getId(),"teste"));
        assertFalse(carrinho.isFinalizado());
    }

    @Test void rn0031_somaAdicoesDoMesmoLivroERejeitaExcesso() {
        service.item(carrinho.getId(),livro.getId(),19,true,"teste"); assertEquals(20,carrinho.getItens().getFirst().getQuantidade());
        assertThrows(IllegalArgumentException.class,()->service.item(carrinho.getId(),livro.getId(),1,true,"teste"));
        assertThrows(IllegalArgumentException.class,()->service.item(carrinho.getId(),livro.getId(),21,false,"teste"));
        assertEquals(20,carrinho.getItens().getFirst().getQuantidade());
    }
    @Test void rf0034_freteMudaComPesoEEstado() {
        assertEquals(new BigDecimal("10.00"),service.frete(carrinho));
        service.item(carrinho.getId(),livro.getId(),3,false,"teste"); assertEquals(new BigDecimal("12.00"),service.frete(carrinho));
        carrinho.getEndereco().setEstado("RJ"); assertEquals(new BigDecimal("16.00"),service.frete(carrinho));
        carrinho.getEndereco().setEstado("PR"); assertEquals(new BigDecimal("24.00"),service.frete(carrinho));
    }
    @Test void rnf0012_auditaEscritasSemNumeroDoCartaoOuCvv() {
        cartao("40.00"); service.finalizar(carrinho.getId(),"teste");
        assertTrue(logs.findAll().stream().anyMatch(l->l.getOperacao().equals("CRIAR_PEDIDO") && l.getDepois().contains("EM PROCESSAMENTO")));
        assertTrue(logs.findAll().stream().allMatch(l->l.getDataHora()!=null && l.getUsuario()!=null));
        assertFalse(logs.findAll().stream().anyMatch(l->l.getDepois().contains("4111111111111111") || l.getDepois().contains("codigoSeguranca")));
    }
}
