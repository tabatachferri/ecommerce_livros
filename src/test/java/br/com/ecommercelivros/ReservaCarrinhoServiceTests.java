package br.com.ecommercelivros;

import br.com.ecommercelivros.form.CartaoForm;
import br.com.ecommercelivros.form.EntradaForm;
import br.com.ecommercelivros.form.LivroForm;
import br.com.ecommercelivros.model.CarrinhoCompra;
import br.com.ecommercelivros.model.Cupom;
import br.com.ecommercelivros.model.ItemCarrinho;
import br.com.ecommercelivros.model.Livro;
import br.com.ecommercelivros.model.LogOperacao;
import br.com.ecommercelivros.model.PagamentoPedido;
import br.com.ecommercelivros.model.PedidoCompra;
import br.com.ecommercelivros.repository.CarrinhoCompraRepository;
import br.com.ecommercelivros.repository.ClienteRepository;
import br.com.ecommercelivros.repository.CupomRepository;
import br.com.ecommercelivros.repository.LivroRepository;
import br.com.ecommercelivros.repository.LogOperacaoRepository;
import br.com.ecommercelivros.repository.PedidoCompraRepository;
import br.com.ecommercelivros.repository.TransacaoClienteRepository;
import br.com.ecommercelivros.repository.UsoCupomRepository;
import br.com.ecommercelivros.service.ClienteService;
import br.com.ecommercelivros.service.CompraService;
import br.com.ecommercelivros.service.PagamentoService;
import br.com.ecommercelivros.service.OperadoraCartao;
import br.com.ecommercelivros.service.ReservaCarrinhoService;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.*;

/** Intervenção RN0032/RN0044/RN0045/RNF0042: verifica reserva persistida e limites temporais no servidor.
 * O relógio é exclusivo deste contexto de teste; nenhum endpoint de produção permite alterar o tempo. */
@SpringBootTest(properties = {"livraria.carrinho.agendamento-habilitado=false", "livraria.carrinho.prazo=PT30M"})
@ActiveProfiles("e2e")
@Import(ReservaCarrinhoServiceTests.TempoReservaTeste.class)
@Transactional
class ReservaCarrinhoServiceTests {
    private static final String ATOR = "teste-reserva";
    private static final Instant INICIO = Instant.parse("2026-10-19T12:00:00Z");
    private static final String ACEITO = "4111111111111111";
    private static final String RECUSADO = "4000000000000002";
    private static final String INDISPONIVEL = "4000000000009995";

    @Autowired CompraService compras;
    @Autowired PagamentoService pagamentos;
    @Autowired OperadoraCartao operadora;
    @Autowired ReservaCarrinhoService reservas;
    @Autowired ClienteService clientesService;
    @Autowired ClienteRepository clientes;
    @Autowired LivroRepository livros;
    @Autowired CarrinhoCompraRepository carrinhos;
    @Autowired PedidoCompraRepository pedidos;
    @Autowired TransacaoClienteRepository transacoes;
    @Autowired UsoCupomRepository usos;
    @Autowired CupomRepository cupons;
    @Autowired LogOperacaoRepository logs;
    @Autowired PlatformTransactionManager manager;
    @Autowired EntityManager em;
    @Autowired RelogioReserva relogio;

    private Long clienteId;
    private Long livroId;
    private String carrinhoId;

    // Intervenção: a preparação usa cadastro e entrada reais; a transação explícita também atende ao teste concorrente.
    @BeforeEach
    void preparar() {
        relogio.definir(INICIO);
        new TransactionTemplate(manager).executeWithoutResult(tx -> {
            clienteId = clientes.findAll().stream().filter(c -> "historico@exemplo.com".equals(c.getEmail()))
                    .findFirst().orElseThrow().getId();
            livroId = novoLivro(20).getId();
            carrinhoId = compras.abrir(clienteId, ATOR).getId();
        });
    }

    // Intervenção: livros próprios evitam interferência entre cenários, mantendo preço unitário R$ 30 e estoque conhecido.
    private Livro novoLivro(int estoque) {
        LivroForm form = new LivroForm();
        form.setTitulo("Livro de reserva " + UUID.randomUUID()); form.setAutor("Autor de teste");
        form.setCategorias("Literatura"); form.setAno(2026); form.setEditora("Editora de teste");
        form.setEdicao("1"); form.setIsbn(UUID.randomUUID().toString()); form.setPaginas(100);
        form.setSinopse("Massa isolada para os limites de reserva do carrinho.");
        form.setAltura(new BigDecimal("20")); form.setLargura(new BigDecimal("15"));
        form.setProfundidade(new BigDecimal("2")); form.setPeso(new BigDecimal("0.5"));
        form.setCodigoBarras("123456"); form.setGrupo("Padrao");
        Livro livro = compras.cadastrarLivro(form, ATOR);
        EntradaForm entrada = new EntradaForm(); entrada.setLivroId(livro.getId()); entrada.setQuantidade(estoque);
        entrada.setCusto(new BigDecimal("25.00")); entrada.setFornecedor("Distribuidora HF");
        entrada.setDataEntrada(LocalDate.now()); compras.entrada(entrada, ATOR);
        return livro;
    }

    private void adicionar(int quantidade) { compras.item(carrinhoId, livroId, quantidade, true, ATOR); }
    private String outroCarrinho() { return compras.abrir(clienteId, ATOR).getId(); }
    private Livro livro() { return livros.findById(livroId).orElseThrow(); }
    private CarrinhoCompra carrinho() { return carrinhos.findById(carrinhoId).orElseThrow(); }
    private int disponivelParaOutro() { return reservas.disponivel(livro(), "carrinho-sem-reserva"); }

    // Intervenção: consulta após limpar o contexto confere os dados gravados, não apenas objetos alterados em memória.
    private CarrinhoCompra recarregar() { em.flush(); em.clear(); return carrinho(); }
    private PedidoCompra recarregarPedido(Long id) { em.flush(); em.clear(); return pedidos.findById(id).orElseThrow(); }

    private void endereco() {
        compras.endereco(carrinhoId, clientesService.enderecos(clienteId).getFirst().getId(), null, false, ATOR);
    }

    private void cartao(String numero) {
        cartao(numero, compras.total(carrinho()));
    }

    // Intervenção: aceita parcela explícita para preparar uma seleção válida combinada com cupom no cenário legado.
    private void cartao(String numero, BigDecimal valor) {
        CartaoForm form = new CartaoForm(); form.setNumero(numero); form.setNomeImpresso("Cliente da reserva");
        form.setBandeira("Visa"); form.setCodigoSeguranca("123");
        compras.cartao(carrinhoId, null, form, false, valor, ATOR);
    }

    private PedidoCompra finalizar(String numero) {
        endereco(); cartao(numero);
        PedidoCompra pedido = compras.finalizar(carrinhoId, ATOR);
        assertNotNull(pedido, "Uma reserva válida não pode exigir uma revisão inesperada.");
        em.flush(); return pedido;
    }

    // Intervenção: somente cupons utilizam carga direta, exceção permitida para a preparação acadêmica da demonstração.
    private Cupom cupom(String valor) {
        Cupom cupom = new Cupom(); cupom.setCodigo("RESERVA-" + UUID.randomUUID()); cupom.setTipo("TROCA");
        cupom.setCliente(clientes.findById(clienteId).orElseThrow()); cupom.setValor(new BigDecimal(valor));
        return cupons.saveAndFlush(cupom);
    }

    @Test
    void rn0044_reservaReduzSaldoDeOutrosSemBaixaFisicaENaoDescontaDuasVezesDoProprio() {
        adicionar(4);
        CarrinhoCompra persistido = recarregar();
        assertEquals(20, livro().getEstoque());
        assertEquals(16, disponivelParaOutro());
        assertEquals(20, reservas.disponivel(livro(), carrinhoId));
        assertEquals(4, persistido.getItensAtivos().getFirst().getQuantidade());
        assertTrue(persistido.getItensAtivos().getFirst().isReservaAtiva());
        assertNotNull(persistido.getUltimaInclusaoEm());
        assertEquals(persistido.getUltimaInclusaoEm().plusMinutes(30), persistido.getBloqueioAte());
    }

    @Test
    void rn0031_rn0044_segundoCarrinhoSoReservaSaldoLivre() {
        adicionar(15);
        String outro = outroCarrinho();
        compras.item(outro, livroId, 5, true, ATOR);
        assertEquals(0, disponivelParaOutro());
        assertThrows(IllegalArgumentException.class, () -> compras.item(outro, livroId, 1, true, ATOR));
        assertEquals(15, carrinho().getItensAtivos().getFirst().getQuantidade());
        assertEquals(20, livro().getEstoque());
    }

    @Test
    void rn0044_reduzirQuantidadeLiberaSomenteAsUnidadesDoProprioCarrinho() {
        adicionar(4);
        String outro = outroCarrinho(); compras.item(outro, livroId, 3, true, ATOR);
        compras.item(carrinhoId, livroId, 2, false, ATOR);
        recarregar();
        assertEquals(15, disponivelParaOutro());
        assertEquals(2, carrinho().getItensAtivos().getFirst().getQuantidade());
        assertEquals(3, carrinhos.findById(outro).orElseThrow().getItensAtivos().getFirst().getQuantidade());
        assertEquals(20, livro().getEstoque());
    }

    @Test
    void rf0031_rn0044_excluirItemLiberaReservaSemLiberarADeOutroCarrinho() {
        adicionar(4);
        String outro = outroCarrinho(); compras.item(outro, livroId, 3, true, ATOR);
        compras.remover(carrinhoId, livroId, ATOR);
        assertTrue(recarregar().getItensAtivos().isEmpty());
        assertEquals(17, disponivelParaOutro());
        assertTrue(carrinhos.findById(outro).orElseThrow().getItensAtivos().getFirst().isReservaAtiva());
        assertEquals(20, livro().getEstoque());
    }

    @Test
    void rn0044_ultimaInclusaoRenovaPrazoDeTodosOsProdutos() {
        adicionar(2);
        LocalDateTime primeiroPrazo = carrinho().getBloqueioAte();
        Long segundoLivro = novoLivro(10).getId();
        relogio.avancar(Duration.ofMinutes(10));
        compras.item(carrinhoId, segundoLivro, 1, true, ATOR);
        assertEquals(primeiroPrazo.plusMinutes(10), recarregar().getBloqueioAte());
        relogio.definir(INICIO.plus(Duration.ofMinutes(30)));
        reservas.processarPendentes();
        assertEquals(2, recarregar().getItensAtivos().size());
        assertFalse(carrinho().isExpirado());
    }

    @Test
    void rn0044_editarQuantidadeOuConsultarNaoRenovaPrazo() {
        adicionar(2);
        LocalDateTime prazo = carrinho().getBloqueioAte();
        LocalDateTime ultimaInclusao = carrinho().getUltimaInclusaoEm();
        relogio.avancar(Duration.ofMinutes(10));
        compras.item(carrinhoId, livroId, 3, false, ATOR);
        compras.carrinho(carrinhoId);
        assertEquals(prazo, recarregar().getBloqueioAte());
        assertEquals(ultimaInclusao, carrinho().getUltimaInclusaoEm());
    }

    @Test
    void rn0044_avisaNoLimiteExatoDeCincoMinutosAntesSemAvisarAntes() {
        adicionar(2);
        relogio.avancar(Duration.ofMinutes(24).plusSeconds(59));
        reservas.processarPendentes();
        assertNull(recarregar().getAvisoReserva());
        relogio.avancar(Duration.ofSeconds(1));
        reservas.processarPendentes();
        CarrinhoCompra avisado = recarregar();
        assertNotNull(avisado.getAvisoReserva());
        assertFalse(avisado.getAvisoReserva().isBlank());
        assertFalse(avisado.isExpirado());
        assertEquals(2, avisado.getItensAtivos().getFirst().getQuantidade());
        assertEquals(LocalDateTime.ofInstant(INICIO.plus(Duration.ofMinutes(30)), ZoneOffset.UTC), avisado.getBloqueioAte());
    }

    @Test
    void rn0044_rn0045_rnf0042_expiraNoLimiteRemoveTodasUnidadesEPreservaListagem() {
        adicionar(4);
        compras.item(carrinhoId, novoLivro(10).getId(), 3, true, ATOR);
        relogio.avancar(Duration.ofMinutes(29).plusSeconds(59));
        reservas.processarPendentes();
        assertEquals(2, recarregar().getItensAtivos().size());
        relogio.avancar(Duration.ofSeconds(1));
        reservas.processarPendentes();
        CarrinhoCompra expirado = recarregar();
        assertTrue(expirado.isExpirado()); assertTrue(expirado.isCompraBloqueada());
        assertTrue(expirado.getItensAtivos().isEmpty());
        assertEquals(2, expirado.getItens().size());
        assertEquals(7, expirado.getItens().stream().mapToInt(ItemCarrinho::getQuantidade).sum());
        for (ItemCarrinho retirado : expirado.getItens()) {
            assertTrue(retirado.isRetirado()); assertFalse(retirado.isReservaAtiva());
            assertNotNull(retirado.getMotivoRetirada()); assertFalse(retirado.getMotivoRetirada().isBlank());
            assertNotNull(retirado.getRetiradoEm());
        }
        assertEquals(20, disponivelParaOutro()); assertEquals(20, livro().getEstoque());
    }

    @Test
    void rn0044_rnf0012_manutencaoRepetidaNaoDuplicaRetiradaOuAuditoria() {
        adicionar(3); relogio.avancar(Duration.ofMinutes(30));
        reservas.processarPendentes(); recarregar();
        long quantidadeLogs = logs.count();
        LocalDateTime retiradoEm = carrinho().getItens().getFirst().getRetiradoEm();
        reservas.processarPendentes();
        CarrinhoCompra repetido = recarregar();
        assertEquals(quantidadeLogs, logs.count());
        assertEquals(1, repetido.getItens().size());
        assertEquals(retiradoEm, repetido.getItens().getFirst().getRetiradoEm());
    }

    @Test
    void rnf0042_readicionarNaoSomaQuantidadeVencidaEReservaComPrazoNovo() {
        adicionar(4); relogio.avancar(Duration.ofMinutes(30)); reservas.processarPendentes();
        adicionar(1);
        CarrinhoCompra novo = recarregar();
        assertEquals(1, novo.getItensAtivos().size());
        assertEquals(1, novo.getItensAtivos().getFirst().getQuantidade());
        assertEquals(19, disponivelParaOutro()); assertFalse(novo.isCompraBloqueada());
        assertEquals(LocalDateTime.ofInstant(INICIO.plus(Duration.ofMinutes(60)), ZoneOffset.UTC), novo.getBloqueioAte());
    }

    @Test
    void rn0044_manutencaoSemVisitaDoDonoLiberaUltimasUnidadesParaOutro() {
        adicionar(20);
        relogio.avancar(Duration.ofMinutes(30));
        reservas.processarPendentes();
        String outro = outroCarrinho(); compras.item(outro, livroId, 20, true, ATOR);
        assertTrue(recarregar().getItensAtivos().isEmpty());
        assertEquals(20, carrinhos.findById(outro).orElseThrow().getItensAtivos().getFirst().getQuantidade());
        assertEquals(0, disponivelParaOutro()); assertEquals(20, livro().getEstoque());
    }

    @Test
    void rn0032_reducaoExternaAjustaQuantidadeEExigeRevisaoSemPedidoComTotalAntigo() {
        adicionar(3); endereco(); cartao(ACEITO);
        assertEquals(new BigDecimal("102.00"), compras.total(carrinho()));
        long quantidadePedidos = pedidos.count();
        // Intervenção: simula alteração externa à reserva para exercitar a recuperação obrigatória da RN0032.
        livro().setEstoque(2); em.flush();
        assertNull(compras.finalizar(carrinhoId, ATOR));
        CarrinhoCompra ajustado = recarregar();
        assertEquals(quantidadePedidos, pedidos.count()); assertFalse(ajustado.isFinalizado());
        assertEquals(2, ajustado.getItensAtivos().getFirst().getQuantidade());
        assertEquals(new BigDecimal("70.00"), compras.total(ajustado));
        assertTrue(ajustado.getPagamentos().isEmpty());
        assertNotNull(ajustado.getAvisoReserva());
    }

    @Test
    void rn0032_estoqueZeroRetiraItemComAlertaEImpedeFinalizacao() {
        adicionar(3); endereco(); cartao(ACEITO);
        long quantidadePedidos = pedidos.count();
        livro().setEstoque(0); em.flush();
        assertNull(compras.finalizar(carrinhoId, ATOR));
        CarrinhoCompra ajustado = recarregar();
        assertEquals(quantidadePedidos, pedidos.count());
        assertTrue(ajustado.getItensAtivos().isEmpty()); assertTrue(ajustado.isCompraBloqueada());
        assertNotNull(ajustado.getAvisoReserva());
        assertTrue(ajustado.getItens().getFirst().isRetirado());
        assertFalse(ajustado.getItens().getFirst().isReservaAtiva());
        assertEquals(0, livro().getEstoque());
    }

    @Test
    void rn0044_finalizarMantemPrazoEReservaEValidacaoTardiaNaoConsultaOperadoraNemBaixa() {
        adicionar(2); LocalDateTime prazo = carrinho().getBloqueioAte();
        relogio.avancar(Duration.ofMinutes(5));
        Long pedidoId = finalizar(ACEITO).getId();
        assertEquals(prazo, recarregar().getBloqueioAte());
        assertEquals(18, disponivelParaOutro()); assertEquals(20, livro().getEstoque());
        relogio.definir(INICIO.plus(Duration.ofMinutes(30)));
        reservas.processarPendentes();
        PedidoCompra pendente = recarregarPedido(pedidoId);
        assertEquals("EM PROCESSAMENTO", pendente.getStatus()); assertTrue(pendente.isReservaExpirada());
        assertFalse(pendente.isEstoqueBaixado());
        assertEquals("EM PROCESSAMENTO", pagamentos.validar(pedidoId, ATOR).getStatus());
        pendente = recarregarPedido(pedidoId);
        assertTrue(pendente.getPagamentos().stream().allMatch(p -> p.getResultadoOperadora() == null));
        assertEquals(20, livro().getEstoque()); assertEquals(20, disponivelParaOutro());
    }

    @Test
    void rn0044_expirarPedidoPendenteDevolveCupomProprioESeguraCreditoDaDiferenca() {
        adicionar(1); endereco(); Cupom original = cupom("50.00");
        compras.cupons(carrinhoId, original.getCodigo(), ATOR);
        PedidoCompra pedido = compras.finalizar(carrinhoId, ATOR); assertNotNull(pedido);
        Long pedidoId = pedido.getId(), cupomId = original.getId(), diferencaId = pedido.getCupomGerado().getId();
        assertTrue(original.isUtilizado()); assertFalse(pedido.getCupomGerado().isLiberado());
        relogio.avancar(Duration.ofMinutes(30)); reservas.processarPendentes();
        pedido = recarregarPedido(pedidoId);
        Cupom devolvido = cupons.findById(cupomId).orElseThrow();
        assertTrue(pedido.isReservaExpirada()); assertEquals("EM PROCESSAMENTO", pedido.getStatus());
        assertFalse(devolvido.isUtilizado()); assertNull(devolvido.getPedidoUtilizacaoId());
        assertFalse(cupons.findById(diferencaId).orElseThrow().isLiberado());
        assertEquals(20, livro().getEstoque());
    }

    @Test
    void rn0028_rf0053_aprovacaoConsomeReservaUmaVezENaoExpiraPedidoAprovado() {
        adicionar(2); Long pedidoId = finalizar(ACEITO).getId();
        relogio.avancar(Duration.ofMinutes(29)); pagamentos.validar(pedidoId, ATOR);
        PedidoCompra aprovado = recarregarPedido(pedidoId);
        assertEquals("APROVADA", aprovado.getStatus()); assertTrue(aprovado.isEstoqueBaixado());
        assertEquals(18, livro().getEstoque()); assertEquals(18, disponivelParaOutro());
        assertTrue(carrinho().getItens().stream().noneMatch(ItemCarrinho::isReservaAtiva));
        relogio.avancar(Duration.ofHours(1)); reservas.processarPendentes();
        pagamentos.validar(pedidoId, ATOR); aprovado = recarregarPedido(pedidoId);
        assertEquals("APROVADA", aprovado.getStatus()); assertFalse(aprovado.isReservaExpirada());
        assertEquals(18, livro().getEstoque());
    }

    @Test
    void rn0028_reprovacaoLiberaSomenteReservaDoPedidoSemAlterarEstoque() {
        adicionar(2);
        String outro = outroCarrinho(); compras.item(outro, livroId, 3, true, ATOR);
        Long pedidoId = finalizar(RECUSADO).getId();
        assertEquals(15, disponivelParaOutro());
        pagamentos.validar(pedidoId, ATOR);
        PedidoCompra reprovado = recarregarPedido(pedidoId);
        assertEquals("REPROVADA", reprovado.getStatus()); assertFalse(reprovado.isEstoqueBaixado());
        assertEquals(20, livro().getEstoque()); assertEquals(17, disponivelParaOutro());
        assertTrue(carrinho().getItens().stream().noneMatch(ItemCarrinho::isReservaAtiva));
        assertTrue(carrinhos.findById(outro).orElseThrow().getItensAtivos().getFirst().isReservaAtiva());
    }

    @Test
    void rn0037_rn0044_operadoraIndisponivelMantemReservaAtePrazoSemBaixa() {
        adicionar(1); Long pedidoId = finalizar(INDISPONIVEL).getId();
        pagamentos.validar(pedidoId, ATOR);
        PedidoCompra pendente = recarregarPedido(pedidoId);
        assertEquals("EM PROCESSAMENTO", pendente.getStatus()); assertFalse(pendente.isReservaExpirada());
        assertFalse(pendente.isEstoqueBaixado()); assertEquals(20, livro().getEstoque());
        assertEquals(19, disponivelParaOutro());
        assertTrue(carrinho().getItensAtivos().getFirst().isReservaAtiva());
    }

    @Test
    void rn0044_inclusaoPosteriorDoMesmoProdutoTambemRenovaPrazo() {
        adicionar(2); LocalDateTime primeiroPrazo = carrinho().getBloqueioAte();
        relogio.avancar(Duration.ofMinutes(10)); adicionar(1);
        CarrinhoCompra renovado = recarregar();
        assertEquals(3, renovado.getItensAtivos().getFirst().getQuantidade());
        assertEquals(primeiroPrazo.plusMinutes(10), renovado.getBloqueioAte());
        assertEquals(17, disponivelParaOutro());
    }

    @Test
    void rn0032_rn0044_recuperarLegadoAbertoRespeitaReservaExistenteELimpaSelecaoAntiga() {
        adicionar(3); endereco(); Cupom selecionado = cupom("35.00");
        compras.cupons(carrinhoId, selecionado.getCodigo(), ATOR);
        cartao(ACEITO, new BigDecimal("67.00"));
        assertEquals(new BigDecimal("102.00"), compras.total(carrinho()));
        assertEquals(1, carrinho().getPagamentos().size());
        assertEquals(List.of(selecionado.getCodigo()), carrinho().getCodigosCupons());
        long quantidadePedidos = pedidos.count();
        // Intervenção: remove somente os metadados inexistentes nas versões antigas e confirma a condição no banco.
        CarrinhoCompra legado = carrinho();
        legado.getItens().getFirst().setReservaAtiva(false);
        legado.setUltimaInclusaoEm(null); legado.setBloqueioAte(null);
        em.flush(); em.clear();
        relogio.avancar(Duration.ofMinutes(10));
        String outro = outroCarrinho(); compras.item(outro, livroId, 19, true, ATOR);
        // Intervenção: a consulta recupera o legado sem tomar unidades de quem já possuía uma reserva válida.
        compras.carrinho(carrinhoId);
        legado = recarregar();
        LocalDateTime agora = LocalDateTime.ofInstant(relogio.instant(), ZoneOffset.UTC);
        assertEquals(agora, legado.getUltimaInclusaoEm()); assertEquals(agora.plusMinutes(30), legado.getBloqueioAte());
        assertEquals(1, legado.getItensAtivos().getFirst().getQuantidade());
        assertTrue(legado.getItensAtivos().getFirst().isReservaAtiva());
        assertNotNull(legado.getAvisoReserva()); assertTrue(legado.getAvisoReserva().contains("RN0032"));
        assertTrue(legado.getPagamentos().isEmpty()); assertTrue(legado.getCodigosCupons().isEmpty());
        assertEquals(19, carrinhos.findById(outro).orElseThrow().getItensAtivos().getFirst().getQuantidade());
        assertEquals(20, livro().getEstoque()); assertEquals(0, disponivelParaOutro());
        assertEquals(quantidadePedidos, pedidos.count()); assertFalse(legado.isFinalizado());
        assertFalse(cupons.findById(selecionado.getId()).orElseThrow().isUtilizado());
    }

    @Test
    void rn0037_rn0044_retornoAceitoDepoisDoPrazoNaoAprovaNemBaixaEstoque() {
        adicionar(1); Long pedidoId = finalizar(ACEITO).getId();
        AtomicInteger chamadas = new AtomicInteger();
        // Intervenção: a operadora demora enquanto o relógio do servidor avança; não substitui o bean dos demais testes.
        OperadoraCartao lenta = new OperadoraCartao() {
            @Override
            public Retorno validarAceite(PagamentoPedido pagamento, String chaveIdempotencia) {
                chamadas.incrementAndGet();
                relogio.avancar(Duration.ofMinutes(30));
                return operadora.validarAceite(pagamento, chaveIdempotencia);
            }
            @Override public String origem() { return operadora.origem(); }
            @Override public boolean simulacao() { return operadora.simulacao(); }
        };
        PagamentoService validacaoLenta = new PagamentoService(pedidos, livros, cupons, transacoes, logs, lenta,
                usos, reservas, carrinhos, em);
        // Intervenção: o serviço manual não tem proxy; a transação explícita preserva as mesmas garantias de persistência.
        PedidoCompra retorno = new TransactionTemplate(manager).execute(tx -> validacaoLenta.validar(pedidoId, ATOR));
        assertNotNull(retorno); assertEquals(1, chamadas.get());
        PedidoCompra pendente = recarregarPedido(pedidoId);
        assertEquals("EM PROCESSAMENTO", pendente.getStatus()); assertTrue(pendente.isReservaExpirada());
        assertFalse(pendente.isEstoqueBaixado()); assertEquals(20, livro().getEstoque());
        // Intervenção: o aceite técnico pode permanecer como evidência; ele não autoriza consumo de uma reserva vencida.
        assertEquals("ACEITA", pendente.getPagamentos().getFirst().getResultadoOperadora());
        assertEquals(20, disponivelParaOutro());
        String outro = outroCarrinho(); compras.item(outro, livroId, 20, true, ATOR);
        assertEquals(20, carrinhos.findById(outro).orElseThrow().getItensAtivos().getFirst().getQuantidade());
        assertEquals(20, livro().getEstoque()); assertEquals(0, disponivelParaOutro());
    }

    @Test
    void rnf0012_avisoEExpiracaoAuditamResponsavelDataHoraEDadosSemCredenciais() {
        adicionar(2); endereco(); cartao(ACEITO);
        relogio.avancar(Duration.ofMinutes(25)); reservas.processarPendentes();
        relogio.avancar(Duration.ofMinutes(5)); reservas.processarPendentes(); recarregar();
        List<String> operacoes = List.of("AVISAR_EXPIRACAO_RESERVA", "EXPIRAR_ITEM_CARRINHO", "EXPIRAR_CARRINHO");
        List<LogOperacao> registros = logs.findAll().stream()
                .filter(log -> carrinhoId.equals(log.getReferencia()) && operacoes.contains(log.getOperacao())).toList();
        assertEquals(3, registros.size());
        for (String operacao : operacoes) assertEquals(1L, registros.stream().filter(log -> operacao.equals(log.getOperacao())).count());
        for (LogOperacao log : registros) {
            // Intervenção: compara o instante de cada evento ao relógio controlado e identifica a manutenção automática.
            long minutos = "AVISAR_EXPIRACAO_RESERVA".equals(log.getOperacao()) ? 25 : 30;
            assertEquals(LocalDateTime.ofInstant(INICIO.plus(Duration.ofMinutes(minutos)), ZoneOffset.UTC), log.getDataHora());
            assertEquals("sistema-reservas", log.getUsuario());
            assertNotNull(log.getAntes()); assertNotNull(log.getDepois());
            assertFalse(log.getAntes().isBlank()); assertFalse(log.getDepois().isBlank());
            assertNotEquals(log.getAntes(), log.getDepois());
            String texto = log.getAntes() + log.getDepois();
            assertFalse(texto.contains(ACEITO)); assertFalse(texto.contains("Historico@2026"));
            assertFalse(texto.contains("codigoSeguranca")); assertFalse(texto.contains("numeroProtegido"));
            assertFalse(texto.toLowerCase(java.util.Locale.ROOT).contains("cvv"));
        }
        LogOperacao retirada = registros.stream().filter(log -> "EXPIRAR_ITEM_CARRINHO".equals(log.getOperacao())).findFirst().orElseThrow();
        assertTrue(retirada.getAntes().contains("reservaAtiva=true"));
        assertTrue(retirada.getDepois().contains("reservaAtiva=false"));
        assertTrue(retirada.getDepois().contains("retirado=true"));
        assertTrue(retirada.getDepois().contains("quantidade=2"));
    }

    // Intervenção: reproduz a entrada física concorrente depois da leitura de um pedido antigo e antes do bloqueio de estoque.
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void rn0028_rf0053_aprovarLegadoNaoSobrescreveEntradaConcorrenteComSaldoAntigo() throws Exception {
        Long pedidoId = new TransactionTemplate(manager).execute(tx -> {
            adicionar(1);
            PedidoCompra pedido = finalizar(ACEITO);
            CarrinhoCompra legado = carrinho();
            legado.setUltimaInclusaoEm(null); legado.setBloqueioAte(null);
            legado.getItens().getFirst().setReservaAtiva(false);
            return pedido.getId();
        });
        assertNotNull(pedidoId);
        ExecutorService executor = Executors.newSingleThreadExecutor();
        AtomicInteger entradasExecutadas = new AtomicInteger();
        // Intervenção: todos os métodos continuam usando o repositório real; somente o intervalo anterior ao lock é controlado.
        LivroRepository repositorioComEntrada = org.mockito.Mockito.mock(LivroRepository.class,
                org.mockito.AdditionalAnswers.delegatesTo(livros));
        try {
            org.mockito.Mockito.doAnswer(chamada -> {
                if (entradasExecutadas.compareAndSet(0, 1)) {
                    assertEquals(20, em.find(Livro.class, livroId).getEstoque());
                    Future<?> entrada = executor.submit(() -> {
                        EntradaForm form = new EntradaForm(); form.setLivroId(livroId); form.setQuantidade(5);
                        form.setCusto(new BigDecimal("25.00")); form.setFornecedor("Distribuidora HF");
                        form.setDataEntrada(LocalDate.now());
                        // Intervenção: outra thread abre e confirma uma transação real antes de a aprovação obter o lock do livro.
                        compras.entrada(form, ATOR + "-entrada-concorrente");
                    });
                    entrada.get(20, TimeUnit.SECONDS);
                }
                return livros.bloquear(livroId);
            }).when(repositorioComEntrada).bloquear(livroId);
            PagamentoService validacao = new PagamentoService(pedidos, repositorioComEntrada, cupons, transacoes, logs,
                    operadora, usos, reservas, carrinhos, em);
            PedidoCompra retorno = new TransactionTemplate(manager).execute(tx -> validacao.validar(pedidoId, ATOR));
            assertNotNull(retorno); assertEquals("APROVADA", retorno.getStatus());
            assertEquals(1, entradasExecutadas.get());
            new TransactionTemplate(manager).executeWithoutResult(tx -> {
                PedidoCompra persistido = pedidos.findById(pedidoId).orElseThrow();
                assertEquals("APROVADA", persistido.getStatus()); assertTrue(persistido.isEstoqueBaixado());
                assertEquals(new BigDecimal("40.00"), persistido.getTotal());
                assertEquals(1, persistido.getItens().getFirst().getQuantidade());
                assertEquals(24, livro().getEstoque(), "A baixa deve preservar a entrada: 20 + 5 - 1, sem restaurar o saldo antigo de 19.");
            });
        } finally {
            executor.shutdownNow(); assertTrue(executor.awaitTermination(10, TimeUnit.SECONDS));
        }
    }

    // Intervenção: duas transações reais disputam o último exemplar, sem a transação externa reversível dos demais testes.
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void rn0031_rn0044_concorrenciaDaUltimaUnidadeNaoGeraDuasReservas() throws Exception {
        String outro = new TransactionTemplate(manager).execute(tx -> {
            livro().setEstoque(1);
            return outroCarrinho();
        });
        assertNotNull(outro);
        CountDownLatch prontas = new CountDownLatch(2), inicio = new CountDownLatch(1);
        ExecutorService executor = Executors.newFixedThreadPool(2);
        try {
            Future<Boolean> primeira = executor.submit(() -> reservarConcorrentemente(carrinhoId, prontas, inicio));
            Future<Boolean> segunda = executor.submit(() -> reservarConcorrentemente(outro, prontas, inicio));
            assertTrue(prontas.await(10, TimeUnit.SECONDS)); inicio.countDown();
            List<Boolean> resultados = List.of(primeira.get(30, TimeUnit.SECONDS), segunda.get(30, TimeUnit.SECONDS));
            assertEquals(1L, resultados.stream().filter(Boolean::booleanValue).count());
            new TransactionTemplate(manager).executeWithoutResult(tx -> {
                int quantidade = carrinhos.findAllById(List.of(carrinhoId, outro)).stream()
                        .flatMap(c -> c.getItensAtivos().stream()).mapToInt(ItemCarrinho::getQuantidade).sum();
                assertEquals(1, quantidade); assertEquals(1, livro().getEstoque());
                assertEquals(0, disponivelParaOutro());
            });
        } finally {
            inicio.countDown(); executor.shutdownNow();
            assertTrue(executor.awaitTermination(10, TimeUnit.SECONDS));
        }
    }

    private boolean reservarConcorrentemente(String id, CountDownLatch prontas, CountDownLatch inicio) throws InterruptedException {
        prontas.countDown();
        if (!inicio.await(10, TimeUnit.SECONDS)) throw new AssertionError("Início concorrente não foi liberado.");
        try { compras.item(id, livroId, 1, true, ATOR); return true; }
        catch (IllegalArgumentException indisponivel) { return false; }
    }

    /** Intervenção: substitui apenas a fonte de tempo deste contexto e mantém a zona explícita dos testes de limite. */
    @TestConfiguration
    static class TempoReservaTeste {
        @Bean @Primary
        RelogioReserva relogioReservaTeste() { return new RelogioReserva(new AtomicReference<>(INICIO), ZoneOffset.UTC); }
    }

    static final class RelogioReserva extends Clock {
        private final AtomicReference<Instant> instante;
        private final ZoneId zona;
        private RelogioReserva(AtomicReference<Instant> instante, ZoneId zona) { this.instante = instante; this.zona = zona; }
        void definir(Instant valor) { instante.set(valor); }
        void avancar(Duration duracao) { instante.updateAndGet(atual -> atual.plus(duracao)); }
        @Override public ZoneId getZone() { return zona; }
        @Override public Clock withZone(ZoneId zona) { return new RelogioReserva(instante, zona); }
        @Override public Instant instant() { return instante.get(); }
    }
}
