package br.com.ecommercelivros;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;

import static org.junit.jupiter.api.Assertions.*;

/** Intervenção: verifica RF0039/RF0040/RN0039/RN0040 com banco real, incluindo consistência e concorrência. */
@SpringBootTest
@ActiveProfiles("e2e")
@Transactional
class EntregaServiceTests {
    private static final String ADMIN = "admin.hf";
    @Autowired EntregaService entregas;
    @Autowired CompraService compras;
    @Autowired PagamentoService pagamentos;
    @Autowired ClienteService clientesService;
    @Autowired ClienteRepository clientes;
    @Autowired LivroRepository livros;
    @Autowired PedidoCompraRepository pedidos;
    @Autowired TransacaoClienteRepository transacoes;
    @Autowired LogOperacaoRepository logs;
    @Autowired PlatformTransactionManager manager;
    @Autowired EntityManager em;
    private Long pedidoId;
    private Long livroId;
    private Long clienteId;

    // Intervenção: prepara compra pelas funcionalidades existentes; nenhum cenário depende de pedidos de outro teste.
    @BeforeEach
    void preparar() {
        new TransactionTemplate(manager).executeWithoutResult(tx -> {
            Cliente cliente = clientes.findAll().stream().filter(c -> "historico@exemplo.com".equals(c.getEmail())).findFirst().orElseThrow();
            clienteId = cliente.getId();
            LivroForm f = new LivroForm(); f.setTitulo("Livro entrega"); f.setAutor("Autor teste"); f.setCategorias("Literatura");
            f.setAno(2026); f.setEditora("Editora HF"); f.setEdicao("1"); f.setIsbn(UUID.randomUUID().toString());
            f.setPaginas(100); f.setSinopse("Massa isolada de despacho e entrega."); f.setCodigoBarras("123456"); f.setGrupo("Padrao");
            f.setAltura(new BigDecimal("20")); f.setLargura(new BigDecimal("15")); f.setProfundidade(new BigDecimal("2")); f.setPeso(new BigDecimal("0.5"));
            Livro livro = compras.cadastrarLivro(f, ADMIN); livroId = livro.getId();
            EntradaForm entrada = new EntradaForm(); entrada.setLivroId(livroId); entrada.setQuantidade(20); entrada.setCusto(new BigDecimal("25"));
            entrada.setFornecedor("Distribuidora HF"); entrada.setDataEntrada(LocalDate.now()); compras.entrada(entrada, ADMIN);
            CarrinhoCompra carrinho = compras.abrir(clienteId, ADMIN); compras.item(carrinho.getId(), livroId, 1, true, ADMIN);
            compras.endereco(carrinho.getId(), clientesService.enderecos(clienteId).getFirst().getId(), null, false, ADMIN);
            CartaoForm cartao = new CartaoForm(); cartao.setNumero("4111111111111111"); cartao.setNomeImpresso("Cliente teste");
            cartao.setBandeira("Visa"); cartao.setCodigoSeguranca("123");
            compras.cartao(carrinho.getId(), null, cartao, false, new BigDecimal("40"), ADMIN);
            pedidoId = compras.finalizar(carrinho.getId(), ADMIN).getId(); pagamentos.validar(pedidoId, ADMIN);
        });
    }

    private PedidoCompra recarregar() { em.flush(); em.clear(); return pedidos.findById(pedidoId).orElseThrow(); }
    private long logsPedido(String operacao) {
        return logs.findAll().stream().filter(l -> pedidoId.toString().equals(l.getReferencia()) && operacao.equals(l.getOperacao())).count();
    }

    @Test
    void rf0039_rf0040_cicloPersisteDatasHistoricoEEstoqueUnico() {
        PedidoCompra inicial = recarregar(); LocalDateTime validadoEm = inicial.getValidadoEm();
        long ranking = clientesService.ranking(clienteId), quantidade = transacoes.count();
        entregas.despachar(pedidoId, ADMIN); PedidoCompra despacho = recarregar();
        assertEquals("EM TRANSPORTE", despacho.getStatus()); assertNotNull(despacho.getDespachadoEm()); assertNull(despacho.getEntregueEm());
        assertEquals("EM TRANSPORTE", transacoes.findByPedidoId(pedidoId).orElseThrow().getStatus());
        LocalDateTime despachadoEm = despacho.getDespachadoEm();
        entregas.confirmarEntrega(pedidoId, ADMIN); PedidoCompra entregue = recarregar();
        assertEquals("ENTREGUE", entregue.getStatus()); assertEquals(despachadoEm, entregue.getDespachadoEm());
        assertNotNull(entregue.getEntregueEm()); assertFalse(entregue.getEntregueEm().isBefore(despachadoEm));
        assertEquals(validadoEm, entregue.getValidadoEm()); assertTrue(entregue.isEstoqueBaixado());
        assertEquals(new BigDecimal("40.00"), entregue.getTotal()); assertEquals(1, entregue.getItens().getFirst().getQuantidade());
        assertEquals(19, livros.findById(livroId).orElseThrow().getEstoque());
        assertEquals("ENTREGUE", transacoes.findByPedidoId(pedidoId).orElseThrow().getStatus());
        assertEquals(quantidade, transacoes.count()); assertEquals(ranking, clientesService.ranking(clienteId));
    }

    // Intervenção: partições dos estados anteriores/incompatíveis impedem pular etapas também sem a interface.
    @ParameterizedTest
    @ValueSource(strings = {"EM PROCESSAMENTO", "REPROVADA", "DESCONHECIDO"})
    void rf0039_rejeitaDespachoSemAprovacao(String status) {
        pedidos.findById(pedidoId).orElseThrow().setStatus(status); recarregar(); long antes = logs.count();
        assertThrows(IllegalArgumentException.class, () -> entregas.despachar(pedidoId, ADMIN));
        assertEquals(status, recarregar().getStatus()); assertEquals(antes, logs.count());
    }

    @ParameterizedTest
    @ValueSource(strings = {"EM PROCESSAMENTO", "APROVADA", "REPROVADA", "DESCONHECIDO"})
    void rf0040_rejeitaEntregaSemTransporte(String status) {
        pedidos.findById(pedidoId).orElseThrow().setStatus(status); recarregar(); long antes = logs.count();
        assertThrows(IllegalArgumentException.class, () -> entregas.confirmarEntrega(pedidoId, ADMIN));
        assertEquals(status, recarregar().getStatus()); assertEquals(antes, logs.count());
    }

    @Test
    void rn0039_rn0040_reenviosPreservamDatasENaoRegridemEntrega() {
        entregas.despachar(pedidoId, ADMIN); LocalDateTime data = recarregar().getDespachadoEm(); long antes = logs.count();
        entregas.despachar(pedidoId, ADMIN); assertEquals(data, recarregar().getDespachadoEm()); assertEquals(antes, logs.count());
        entregas.confirmarEntrega(pedidoId, ADMIN); LocalDateTime entregue = recarregar().getEntregueEm(); antes = logs.count();
        entregas.confirmarEntrega(pedidoId, ADMIN); entregas.despachar(pedidoId, ADMIN);
        PedidoCompra pedido = recarregar(); assertEquals("ENTREGUE", pedido.getStatus()); assertEquals(entregue, pedido.getEntregueEm());
        assertEquals(data, pedido.getDespachadoEm()); assertEquals(antes, logs.count());
        assertEquals(1, logsPedido("DESPACHAR_PEDIDO")); assertEquals(1, logsPedido("CONFIRMAR_ENTREGA"));
    }

    @ParameterizedTest
    @ValueSource(strings = {"EM TRANSPORTE", "ENTREGUE"})
    void rn0028_consultaPagamentoDepoisDoDespachoNaoRepeteBaixa(String estado) {
        entregas.despachar(pedidoId, ADMIN); if ("ENTREGUE".equals(estado)) entregas.confirmarEntrega(pedidoId, ADMIN);
        recarregar(); long antes = logs.count(); LocalDateTime validacao = pedidos.findById(pedidoId).orElseThrow().getValidadoEm();
        assertEquals(estado, pagamentos.validar(pedidoId, ADMIN).getStatus());
        assertEquals(validacao, recarregar().getValidadoEm()); assertEquals(antes, logs.count());
        assertEquals(19, livros.findById(livroId).orElseThrow().getEstoque());
    }

    @Test
    void rnf0012_auditoriaIdentificaAdministradorEDadosAlterados() {
        entregas.despachar(pedidoId, ADMIN); entregas.confirmarEntrega(pedidoId, ADMIN); recarregar();
        for (String operacao : List.of("DESPACHAR_PEDIDO", "CONFIRMAR_ENTREGA")) {
            LogOperacao log = logs.findAll().stream().filter(l -> operacao.equals(l.getOperacao()) && pedidoId.toString().equals(l.getReferencia())).findFirst().orElseThrow();
            assertEquals(ADMIN, log.getUsuario()); assertNotNull(log.getDataHora());
            assertTrue(log.getAntes().contains(operacao.equals("DESPACHAR_PEDIDO") ? "status=APROVADA" : "status=EM TRANSPORTE"));
            assertTrue(log.getDepois().contains(operacao.equals("DESPACHAR_PEDIDO") ? "status=EM TRANSPORTE" : "status=ENTREGUE"));
            assertFalse((log.getAntes() + log.getDepois()).contains("4111111111111111"));
        }
    }

    @Test
    void rf0039_pedidoInexistenteOuAtorAusenteNaoEscreve() {
        long antes = logs.count(); assertThrows(IllegalArgumentException.class, () -> entregas.despachar(Long.MAX_VALUE, ADMIN));
        assertThrows(IllegalArgumentException.class, () -> entregas.confirmarEntrega(Long.MAX_VALUE, ADMIN));
        assertThrows(IllegalArgumentException.class, () -> entregas.despachar(pedidoId, " "));
        assertThrows(IllegalArgumentException.class, () -> entregas.confirmarEntrega(pedidoId, null)); assertEquals(antes, logs.count());
    }

    @Test
    void rnf0012_reconciliaHistoricoLegadoSemDuplicarVenda() {
        TransacaoCliente transacao = transacoes.findByPedidoId(pedidoId).orElseThrow(); Long id = transacao.getId();
        transacao.setPedido(null); recarregar(); long quantidade = transacoes.count();
        entregas.despachar(pedidoId, ADMIN); recarregar();
        assertEquals(id, transacoes.findByPedidoId(pedidoId).orElseThrow().getId()); assertEquals(quantidade, transacoes.count());
    }

    // Intervenção: duas transações reais concorrentes devem produzir uma única alteração efetiva por etapa.
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void rn0039_rn0040_concorrenciaNaoDuplicaTransicoes() throws Exception {
        executarConcorrentes(false); executarConcorrentes(true);
        new TransactionTemplate(manager).executeWithoutResult(tx -> {
            assertEquals("ENTREGUE", pedidos.findById(pedidoId).orElseThrow().getStatus());
            assertEquals(1, logsPedido("DESPACHAR_PEDIDO")); assertEquals(1, logsPedido("CONFIRMAR_ENTREGA"));
            assertEquals(19, livros.findById(livroId).orElseThrow().getEstoque());
        });
    }

    private void executarConcorrentes(boolean confirmar) throws Exception {
        CountDownLatch prontas = new CountDownLatch(2), inicio = new CountDownLatch(1);
        ExecutorService executor = Executors.newFixedThreadPool(2);
        try {
            Callable<String> tarefa = () -> {
                prontas.countDown(); if (!inicio.await(10, TimeUnit.SECONDS)) throw new AssertionError("Início não liberado.");
                return confirmar ? entregas.confirmarEntrega(pedidoId, ADMIN).getStatus() : entregas.despachar(pedidoId, ADMIN).getStatus();
            };
            Future<String> a = executor.submit(tarefa), b = executor.submit(tarefa);
            assertTrue(prontas.await(10, TimeUnit.SECONDS)); inicio.countDown();
            assertEquals(confirmar ? "ENTREGUE" : "EM TRANSPORTE", a.get(30, TimeUnit.SECONDS));
            assertEquals(confirmar ? "ENTREGUE" : "EM TRANSPORTE", b.get(30, TimeUnit.SECONDS));
        } finally { inicio.countDown(); executor.shutdownNow(); assertTrue(executor.awaitTermination(10, TimeUnit.SECONDS)); }
    }

    // Intervenção: força falha após alterar status para comprovar rollback real do pedido, histórico e auditoria.
    @ParameterizedTest
    @ValueSource(booleans = {false, true})
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void rnf0012_falhaDeAuditoriaReverteTransicaoInteira(boolean confirmar) {
        // Intervenção: também verifica a entrega, preservando um despacho já confirmado antes da falha.
        if (confirmar) entregas.despachar(pedidoId, ADMIN);
        assertThrows(RuntimeException.class, () -> {
            if (confirmar) entregas.confirmarEntrega(pedidoId, "x".repeat(300));
            else entregas.despachar(pedidoId, "x".repeat(300));
        });
        new TransactionTemplate(manager).executeWithoutResult(tx -> {
            PedidoCompra pedido = pedidos.findById(pedidoId).orElseThrow();
            assertEquals(confirmar ? "EM TRANSPORTE" : "APROVADA", pedido.getStatus());
            if (confirmar) assertNotNull(pedido.getDespachadoEm()); else assertNull(pedido.getDespachadoEm());
            assertNull(pedido.getEntregueEm());
            assertEquals(confirmar ? "EM TRANSPORTE" : "APROVADA", transacoes.findByPedidoId(pedidoId).orElseThrow().getStatus());
            assertEquals(confirmar ? 1 : 0, logsPedido("DESPACHAR_PEDIDO"));
            assertEquals(0, logsPedido("CONFIRMAR_ENTREGA"));
            assertEquals(19, livros.findById(livroId).orElseThrow().getEstoque());
        });
    }
}
