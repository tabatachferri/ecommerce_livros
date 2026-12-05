package br.com.ecommercelivros;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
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
import java.util.*;
import java.util.concurrent.*;

import static org.junit.jupiter.api.Assertions.*;

/** Intervenção RF0041–RF0045/RF0054/RN0041–RN0043/RN0046: comprova o fluxo real de troca e seus efeitos únicos.
 * As massas são criadas pelos serviços de cadastro, estoque, compra, pagamento e entrega; o banco é isolado por e2e. */
@SpringBootTest(properties = "livraria.carrinho.agendamento-habilitado=false")
@ActiveProfiles("e2e")
@Transactional
class TrocaServiceTests {
    private static final String ADMIN = "admin.hf";
    private static final String CLIENTE_ATOR = "cliente-teste-troca";
    private static final String ACEITO = "4111111111111111";

    @Autowired TrocaService trocas;
    @Autowired CompraService compras;
    @Autowired PagamentoService pagamentos;
    @Autowired EntregaService entregas;
    @Autowired ClienteService clientesService;
    @Autowired ClienteRepository clientes;
    @Autowired PedidoCompraRepository pedidos;
    @Autowired PedidoTrocaRepository pedidosTroca;
    @Autowired NotificacaoTrocaRepository notificacoes;
    @Autowired LivroRepository livros;
    @Autowired EntradaEstoqueRepository entradas;
    @Autowired CupomRepository cupons;
    @Autowired LogOperacaoRepository logs;
    @Autowired TransacaoClienteRepository transacoes;
    @Autowired PlatformTransactionManager manager;
    @Autowired EntityManager em;

    private Long clienteId;
    private Long pedidoId;
    private Long livroA;
    private Long livroB;
    private Long itemA;
    private Long itemB;

    // Intervenção: cada caso recebe dois livros próprios e uma compra entregue de 2A + 1B, sem depender de outro cenário.
    @BeforeEach
    void preparar() {
        new TransactionTemplate(manager).executeWithoutResult(tx -> {
            clienteId = clientes.findAll().stream().filter(c -> "historico@exemplo.com".equals(c.getEmail()))
                    .findFirst().orElseThrow().getId();
            livroA = novoLivro("25.00"); livroB = novoLivro("15.00");
            PedidoCompra pedido = novaCompra(clienteId, Map.of(livroA, 2, livroB, 1));
            pedidoId = pedido.getId();
            itemA = pedido.getItens().stream().filter(i -> livroA.equals(i.getLivroId())).findFirst().orElseThrow().getId();
            itemB = pedido.getItens().stream().filter(i -> livroB.equals(i.getLivroId())).findFirst().orElseThrow().getId();
        });
    }

    // Intervenção: entrada anterior à compra fornece custo e fornecedor rastreáveis para a futura reentrada.
    private Long novoLivro(String custo) {
        LivroForm form = new LivroForm(); form.setTitulo("Livro de troca " + UUID.randomUUID());
        form.setAutor("Autor de teste"); form.setCategorias("Literatura"); form.setAno(2026);
        form.setEditora("Editora HF"); form.setEdicao("1"); form.setIsbn(UUID.randomUUID().toString());
        form.setPaginas(100); form.setSinopse("Massa isolada da troca de livros.");
        form.setAltura(new BigDecimal("20")); form.setLargura(new BigDecimal("15"));
        form.setProfundidade(new BigDecimal("2")); form.setPeso(new BigDecimal("0.5"));
        form.setCodigoBarras("123456"); form.setGrupo("Padrao");
        Long id = compras.cadastrarLivro(form, ADMIN).getId();
        entrada(id, 20, custo, LocalDate.now().minusDays(2));
        return id;
    }

    private void entrada(Long livro, int quantidade, String custo, LocalDate data) {
        EntradaForm form = new EntradaForm(); form.setLivroId(livro); form.setQuantidade(quantidade);
        form.setCusto(new BigDecimal(custo)); form.setFornecedor("Distribuidora HF"); form.setDataEntrada(data);
        compras.entrada(form, ADMIN);
    }

    private String abrirCheckout(Long cliente, Map<Long, Integer> quantidades) {
        String id = compras.abrir(cliente, CLIENTE_ATOR).getId();
        quantidades.forEach((livro, quantidade) -> compras.item(id, livro, quantidade, true, CLIENTE_ATOR));
        compras.endereco(id, clientesService.enderecos(cliente).getFirst().getId(), null, false, CLIENTE_ATOR);
        return id;
    }

    private void cartao(String carrinho, BigDecimal valor) {
        CartaoForm form = new CartaoForm(); form.setNumero(ACEITO); form.setNomeImpresso("Cliente da troca");
        form.setBandeira("Visa"); form.setCodigoSeguranca("123");
        compras.cartao(carrinho, null, form, false, valor, CLIENTE_ATOR);
    }

    private PedidoCompra novaCompra(Long cliente, Map<Long, Integer> quantidades) {
        String carrinho = abrirCheckout(cliente, quantidades);
        cartao(carrinho, compras.total(compras.carrinho(carrinho)));
        PedidoCompra pedido = compras.finalizar(carrinho, CLIENTE_ATOR);
        assertNotNull(pedido); pagamentos.validar(pedido.getId(), ADMIN);
        entregas.despachar(pedido.getId(), ADMIN); entregas.confirmarEntrega(pedido.getId(), ADMIN);
        return pedido;
    }

    private String chave() { return UUID.randomUUID().toString(); }
    private Map<Long, Integer> integral() { return Map.of(itemA, 2, itemB, 1); }
    private PedidoCompra pedido() { return pedidos.findById(pedidoId).orElseThrow(); }
    private PedidoTroca solicitarA(int quantidade) {
        return trocas.solicitar(pedidoId, clienteId, Map.of(itemA, quantidade), chave(), CLIENTE_ATOR).getFirst();
    }
    private PedidoTroca recarregar(Long id) { em.flush(); em.clear(); return pedidosTroca.findById(id).orElseThrow(); }
    private PedidoCompra recarregarPedido() { em.flush(); em.clear(); return pedido(); }
    private int estoque(Long id) { return livros.findById(id).orElseThrow().getEstoque(); }

    // Intervenção: cliente adicional é cadastrado com seus próprios dados válidos, para testar isolamento por proprietário.
    private Long outroCliente() {
        ClienteForm form = new ClienteForm(); form.setNome("Outro cliente " + UUID.randomUUID());
        form.setGenero("Feminino"); form.setDataNascimento(LocalDate.of(1995, 5, 15));
        form.setCpf(cpfSintetico()); form.setEmail("troca-" + UUID.randomUUID() + "@example.com");
        form.setTipoTelefone("Celular"); form.setDdd("11"); form.setTelefone("999998888");
        form.setSenha("Troca@2026"); form.setConfirmacaoSenha(form.getSenha());
        EnderecoForm endereco = new EnderecoForm(); endereco.setApelido("Casa"); endereco.setTipoResidencia("Casa");
        endereco.setTipoLogradouro("Rua"); endereco.setLogradouro("Flores"); endereco.setNumero("10");
        endereco.setBairro("Centro"); endereco.setCep("08700000"); endereco.setCidade("Mogi das Cruzes");
        endereco.setEstado("SP"); endereco.setPais("Brasil");
        endereco.setResidencial(true); endereco.setCobranca(true); endereco.setEntrega(true); form.setEndereco(endereco);
        return clientesService.cadastrar(form, CLIENTE_ATOR).getId();
    }

    private String cpfSintetico() {
        StringBuilder cpf = new StringBuilder(String.valueOf(ThreadLocalRandom.current().nextInt(100000000, 999999999)));
        for (int posicao = 9; posicao <= 10; posicao++) {
            int soma = 0;
            for (int i = 0; i < posicao; i++) soma += (cpf.charAt(i) - '0') * (posicao + 1 - i);
            int digito = (soma * 10) % 11; cpf.append(digito == 10 ? 0 : digito);
        }
        return cpf.toString();
    }

    @Test
    void rf0041_rn0041_trocaParcialCriaPedidoDoItemSemAlterarCompraOuGerarCredito() {
        long cuponsAntes = cupons.count();
        PedidoTroca troca = recarregar(solicitarA(1).getId());
        assertEquals(pedidoId, troca.getPedidoCompra().getId()); assertEquals(itemA, troca.getItemPedido().getId());
        assertEquals(1, troca.getQuantidade()); assertEquals("EM TROCA", troca.getStatus());
        assertNotNull(troca.getSolicitadoEm()); assertNull(troca.getAutorizadoEm()); assertNull(troca.getRecebidoEm());
        assertNull(troca.getCupom()); assertEquals(cuponsAntes, cupons.count());
        assertEquals("ENTREGUE", pedido().getStatus());
        assertEquals("ENTREGUE", transacoes.findByPedidoId(pedidoId).orElseThrow().getStatus());
        assertEquals(18, estoque(livroA)); assertEquals(19, estoque(livroB));
    }

    @Test
    void rn0041_rn0042_trocaIntegralAgregaEtapasESincronizaHistoricoSemOutraVenda() {
        long quantidadeTransacoes = transacoes.count(), ranking = clientesService.ranking(clienteId);
        List<PedidoTroca> solicitadas = trocas.solicitar(pedidoId, clienteId, integral(), chave(), CLIENTE_ATOR);
        assertEquals(2, solicitadas.size()); assertEquals("EM TROCA", recarregarPedido().getStatus());
        assertEquals("EM TROCA", transacoes.findByPedidoId(pedidoId).orElseThrow().getStatus());
        trocas.autorizar(solicitadas.get(0).getId(), ADMIN);
        assertEquals("EM TROCA", recarregarPedido().getStatus());
        trocas.autorizar(solicitadas.get(1).getId(), ADMIN);
        assertEquals("TROCA AUTORIZADA", recarregarPedido().getStatus());
        trocas.receber(solicitadas.get(0).getId(), false, ADMIN);
        assertEquals("TROCA AUTORIZADA", recarregarPedido().getStatus());
        trocas.receber(solicitadas.get(1).getId(), false, ADMIN);
        assertEquals("TROCADO", recarregarPedido().getStatus());
        assertEquals("TROCADO", transacoes.findByPedidoId(pedidoId).orElseThrow().getStatus());
        assertEquals(quantidadeTransacoes, transacoes.count()); assertEquals(ranking, clientesService.ranking(clienteId));
    }

    @Test
    void rf0042_rn0046_autorizarNotificaClienteUmaVezESemCupomPrematuro() {
        PedidoTroca solicitada = solicitarA(1); Long id = solicitada.getId(); long cuponsAntes = cupons.count();
        trocas.autorizar(id, ADMIN); PedidoTroca autorizada = recarregar(id);
        assertEquals("TROCA AUTORIZADA", autorizada.getStatus()); assertNotNull(autorizada.getAutorizadoEm());
        assertNull(autorizada.getCupom()); assertEquals(cuponsAntes, cupons.count());
        LocalDateTime primeiraAutorizacao = autorizada.getAutorizadoEm(); long logsAntes = logs.count();
        trocas.autorizar(id, ADMIN); autorizada = recarregar(id);
        assertEquals(primeiraAutorizacao, autorizada.getAutorizadoEm()); assertEquals(logsAntes, logs.count());
        assertEquals(1, notificacoes.countByTrocaId(id));
        NotificacaoTroca notificacao = notificacoes.findByTrocaId(id).orElseThrow();
        assertEquals(clienteId, notificacao.getCliente().getId()); assertEquals(id, notificacao.getTroca().getId());
        assertNotNull(notificacao.getDataHora()); assertFalse(notificacao.getMensagem().isBlank());
        assertTrue(trocas.notificacoesDoCliente(clienteId).stream().anyMatch(n -> id.equals(n.getTroca().getId())));
    }

    @Test
    void rf0044_rf0045_rf0054_receberComRetornoReentraQuantidadeEEmiteCupomDoCliente() {
        Long id = solicitarA(1).getId(); trocas.autorizar(id, ADMIN);
        long entradasAntes = entradas.count(); trocas.receber(id, true, ADMIN);
        PedidoTroca recebida = recarregar(id);
        assertEquals("TROCADO", recebida.getStatus()); assertNotNull(recebida.getRecebidoEm());
        assertEquals(Boolean.TRUE, recebida.getRetornarEstoque()); assertEquals(19, estoque(livroA));
        assertEquals(19, estoque(livroB)); assertEquals(entradasAntes + 1, entradas.count());
        EntradaEstoque reentrada = recebida.getEntradaEstoque(); assertNotNull(reentrada);
        assertEquals(livroA, reentrada.getLivro().getId()); assertEquals(1, reentrada.getQuantidade());
        assertEquals(new BigDecimal("25.00"), reentrada.getCusto()); assertNotNull(reentrada.getFornecedor());
        assertEquals(LocalDate.now(), reentrada.getDataEntrada());
        Cupom cupom = recebida.getCupom(); assertNotNull(cupom);
        assertEquals("TROCA", cupom.getTipo()); assertEquals(clienteId, cupom.getCliente().getId());
        assertEquals(new BigDecimal("30.00"), cupom.getValor()); assertTrue(cupom.isLiberado()); assertFalse(cupom.isUtilizado());
    }

    @Test
    void rf0044_rf0045_receberSemRetornoGeraCreditoSemEntradaFisica() {
        Long id = solicitarA(2).getId(); long entradasAntes = entradas.count();
        trocas.autorizar(id, ADMIN); trocas.receber(id, false, ADMIN);
        PedidoTroca recebida = recarregar(id);
        assertEquals("TROCADO", recebida.getStatus()); assertEquals(Boolean.FALSE, recebida.getRetornarEstoque());
        assertNull(recebida.getEntradaEstoque()); assertEquals(entradasAntes, entradas.count());
        assertEquals(18, estoque(livroA)); assertEquals(new BigDecimal("60.00"), recebida.getCupom().getValor());
        assertEquals("ENTREGUE", pedido().getStatus());
    }

    @Test
    void rf0044_rn0042_receberDiretamenteEmTrocaCumpreOrigemLiteralDoDRS() {
        Long id = solicitarA(1).getId(); trocas.receber(id, false, ADMIN);
        PedidoTroca recebida = recarregar(id);
        assertEquals("TROCADO", recebida.getStatus()); assertNull(recebida.getAutorizadoEm());
        assertNotNull(recebida.getCupom()); assertEquals(0, notificacoes.countByTrocaId(id));
        assertEquals(18, estoque(livroA));
    }

    @Test
    void rn0041_reenvioDeSolicitacaoIgualRetornaMesmosPedidosSemOutraEscrita() {
        String chave = chave(); Map<Long, Integer> selecao = Map.of(itemA, 1, itemB, 1);
        List<PedidoTroca> primeira = trocas.solicitar(pedidoId, clienteId, selecao, chave, CLIENTE_ATOR);
        em.flush(); long quantidade = pedidosTroca.count(), quantidadeLogs = logs.count();
        Map<Long, Integer> ordemInvertida = new LinkedHashMap<>(); ordemInvertida.put(itemB, 1); ordemInvertida.put(itemA, 1);
        List<PedidoTroca> repetida = trocas.solicitar(pedidoId, clienteId, ordemInvertida, chave, CLIENTE_ATOR);
        assertEquals(primeira.stream().map(PedidoTroca::getId).sorted().toList(), repetida.stream().map(PedidoTroca::getId).sorted().toList());
        assertEquals(quantidade, pedidosTroca.count()); assertEquals(quantidadeLogs, logs.count());
        assertTrue(repetida.stream().allMatch(t -> chave.equals(t.getChaveSolicitacao())));
    }

    @Test
    void rn0041_mesmaChaveComConteudoDiferenteNaoCriaOuAlteraTroca() {
        String chave = chave(); Long id = trocas.solicitar(pedidoId, clienteId, Map.of(itemA, 1), chave, CLIENTE_ATOR).getFirst().getId();
        long quantidade = pedidosTroca.count();
        assertThrows(IllegalArgumentException.class, () -> trocas.solicitar(pedidoId, clienteId, Map.of(itemA, 2), chave, CLIENTE_ATOR));
        assertEquals(quantidade, pedidosTroca.count()); assertEquals(1, recarregar(id).getQuantidade());
        assertEquals("ENTREGUE", pedido().getStatus());
    }

    @Test
    void rn0041_solicitacoesAcumuladasLimitamQuantidadeEReconhecemTrocaIntegralPosterior() {
        Long primeira = solicitarA(1).getId(); trocas.receber(primeira, false, ADMIN);
        Long segunda = solicitarA(1).getId();
        assertEquals(0, trocas.saldo(pedido()).get(itemA)); assertEquals(1, trocas.saldo(pedido()).get(itemB));
        assertThrows(IllegalArgumentException.class, () -> solicitarA(1));
        Long terceira = trocas.solicitar(pedidoId, clienteId, Map.of(itemB, 1), chave(), CLIENTE_ATOR).getFirst().getId();
        assertEquals("EM TROCA", recarregarPedido().getStatus());
        trocas.autorizar(segunda, ADMIN); trocas.autorizar(terceira, ADMIN);
        assertEquals("TROCA AUTORIZADA", recarregarPedido().getStatus());
        trocas.receber(segunda, false, ADMIN); trocas.receber(terceira, false, ADMIN);
        assertEquals("TROCADO", recarregarPedido().getStatus());
        assertEquals(3, pedidosTroca.findByPedidoCompraIdOrderByIdAsc(pedidoId).size());
        assertEquals(18, estoque(livroA)); assertEquals(19, estoque(livroB));
    }

    @Test
    void rf0041_clienteDiferenteNaoSolicitaTrocaDeCompraAlheia() {
        Long outro = outroCliente(); long quantidade = pedidosTroca.count();
        assertThrows(IllegalArgumentException.class, () -> trocas.solicitar(pedidoId, outro, Map.of(itemA, 1), chave(), CLIENTE_ATOR));
        assertEquals(quantidade, pedidosTroca.count()); assertEquals("ENTREGUE", recarregarPedido().getStatus());
    }

    @Test
    void rn0043_somenteCompraEntregueAceitaNovaSolicitacao() {
        long quantidade = pedidosTroca.count();
        for (String estado : List.of("EM PROCESSAMENTO", "APROVADA", "REPROVADA", "EM TRANSPORTE", "EM TROCA", "TROCA AUTORIZADA", "TROCADO")) {
            pedido().setStatus(estado); em.flush();
            assertThrows(IllegalArgumentException.class, () -> solicitarA(1), estado);
        }
        assertEquals(quantidade, pedidosTroca.count());
    }

    @Test
    void rf0041_idsInexistentesOuItemDeOutraCompraNaoGeramTroca() {
        PedidoCompra outraCompra = novaCompra(clienteId, Map.of(livroA, 1));
        Long itemEstrangeiro = outraCompra.getItens().getFirst().getId(); long quantidade = pedidosTroca.count();
        assertThrows(IllegalArgumentException.class, () -> trocas.solicitar(Long.MAX_VALUE, clienteId, Map.of(itemA, 1), chave(), CLIENTE_ATOR));
        assertThrows(IllegalArgumentException.class, () -> trocas.solicitar(pedidoId, clienteId, Map.of(Long.MAX_VALUE, 1), chave(), CLIENTE_ATOR));
        assertThrows(IllegalArgumentException.class, () -> trocas.solicitar(pedidoId, clienteId, Map.of(itemEstrangeiro, 1), chave(), CLIENTE_ATOR));
        assertEquals(quantidade, pedidosTroca.count()); assertEquals("ENTREGUE", recarregarPedido().getStatus());
    }

    @Test
    void rn0041_selecaoVaziaOuQuantidadeInvalidaNaoRegistraTroca() {
        long quantidade = pedidosTroca.count(), quantidadeCupons = cupons.count();
        for (Map<Long, Integer> invalida : List.<Map<Long, Integer>>of(Map.of(), Map.of(itemA, 0), Map.of(itemA, -1), Map.of(itemA, 3))) {
            assertThrows(IllegalArgumentException.class, () -> trocas.solicitar(pedidoId, clienteId, invalida, chave(), CLIENTE_ATOR));
        }
        assertEquals(quantidade, pedidosTroca.count()); assertEquals(quantidadeCupons, cupons.count());
        assertEquals(18, estoque(livroA));
    }

    @Test
    void rf0043_consultasAdministrativasEClienteMantemEscopoDeProprietario() {
        Long minha = solicitarA(1).getId(); trocas.autorizar(minha, ADMIN);
        Long outro = outroCliente(); PedidoCompra compraAlheia = novaCompra(outro, Map.of(livroB, 1));
        Long alheia = trocas.solicitar(compraAlheia.getId(), outro, Map.of(compraAlheia.getItens().getFirst().getId(), 1), chave(), CLIENTE_ATOR).getFirst().getId();
        trocas.autorizar(alheia, ADMIN);
        assertTrue(trocas.listar().stream().map(PedidoTroca::getId).toList().containsAll(List.of(minha, alheia)));
        assertTrue(trocas.doCliente(clienteId).stream().anyMatch(t -> minha.equals(t.getId())));
        assertTrue(trocas.doCliente(clienteId).stream().noneMatch(t -> alheia.equals(t.getId())));
        assertTrue(trocas.notificacoesDoCliente(clienteId).stream().anyMatch(n -> minha.equals(n.getTroca().getId())));
        assertTrue(trocas.notificacoesDoCliente(clienteId).stream().noneMatch(n -> alheia.equals(n.getTroca().getId())));
    }

    @Test
    void rf0045_creditoUsaPrecoHistoricoDosItensSemFreteNemPrecoAtualDoCatalogo() {
        assertEquals(new BigDecimal("90.00"), pedido().getTotal()); assertEquals(new BigDecimal("12.00"), pedido().getFrete());
        entrada(livroA, 5, "50.00", LocalDate.now());
        assertEquals(new BigDecimal("60.00"), livros.findById(livroA).orElseThrow().getPreco());
        Long id = solicitarA(2).getId(); trocas.receber(id, false, ADMIN);
        Cupom cupom = recarregar(id).getCupom();
        assertEquals(new BigDecimal("60.00"), cupom.getValor());
        assertEquals(new BigDecimal("90.00"), pedido().getTotal());
        assertEquals(new BigDecimal("30.00"), pedido().getItens().stream().filter(i -> itemA.equals(i.getId())).findFirst().orElseThrow().getPrecoUnitario());
    }

    @Test
    void rf0045_rf0037_cupomRecebidoPodePagarOutraCompraEImpedirSegundoUso() {
        Long id = solicitarA(1).getId(); trocas.receber(id, false, ADMIN); Cupom cupom = recarregar(id).getCupom();
        Long cupomId = cupom.getId(); String codigo = cupom.getCodigo();
        String carrinho = abrirCheckout(clienteId, Map.of(livroA, 1));
        compras.cupons(carrinho, codigo, CLIENTE_ATOR); cartao(carrinho, new BigDecimal("10.00"));
        PedidoCompra nova = compras.finalizar(carrinho, CLIENTE_ATOR); assertNotNull(nova);
        pagamentos.validar(nova.getId(), ADMIN); em.flush(); em.clear();
        assertEquals("APROVADA", pedidos.findById(nova.getId()).orElseThrow().getStatus());
        Cupom usado = cupons.findById(cupomId).orElseThrow(); assertTrue(usado.isUtilizado()); assertEquals(nova.getId(), usado.getPedidoUtilizacaoId());
        String outraTentativa = abrirCheckout(clienteId, Map.of(livroA, 1));
        assertThrows(IllegalArgumentException.class, () -> compras.cupons(outraTentativa, codigo, CLIENTE_ATOR));
        assertEquals(17, estoque(livroA));
    }

    @Test
    void rf0045_cupomGeradoParaUmClienteNaoPodeSerUtilizadoPorOutro() {
        Long id = solicitarA(1).getId(); trocas.receber(id, false, ADMIN); Cupom cupom = recarregar(id).getCupom();
        Long cupomId = cupom.getId(); String codigo = cupom.getCodigo();
        String carrinho = abrirCheckout(outroCliente(), Map.of(livroB, 1));
        assertThrows(IllegalArgumentException.class, () -> compras.cupons(carrinho, codigo, CLIENTE_ATOR));
        assertFalse(cupons.findById(cupomId).orElseThrow().isUtilizado());
        assertEquals(clienteId, cupons.findById(cupomId).orElseThrow().getCliente().getId());
    }

    @Test
    void rf0044_rf0045_reenvioRecebimentoNaoDuplicaEstoqueCupomOuData() {
        Long id = solicitarA(1).getId(); trocas.receber(id, true, ADMIN); PedidoTroca primeira = recarregar(id);
        Long cupomId = primeira.getCupom().getId(), entradaId = primeira.getEntradaEstoque().getId();
        LocalDateTime recebidaEm = primeira.getRecebidoEm(); long quantidadeLogs = logs.count(), quantidadeCupons = cupons.count(), quantidadeEntradas = entradas.count();
        trocas.receber(id, true, ADMIN); PedidoTroca repetida = recarregar(id);
        assertEquals(cupomId, repetida.getCupom().getId()); assertEquals(entradaId, repetida.getEntradaEstoque().getId());
        assertEquals(recebidaEm, repetida.getRecebidoEm()); assertEquals(quantidadeLogs, logs.count());
        assertEquals(quantidadeCupons, cupons.count()); assertEquals(quantidadeEntradas, entradas.count()); assertEquals(19, estoque(livroA));
        assertThrows(IllegalArgumentException.class, () -> trocas.receber(id, false, ADMIN));
        assertEquals(Boolean.TRUE, recarregar(id).getRetornarEstoque());
    }

    @Test
    void rn0028_consultarPagamentoOuEntregaEmEstadosDeTrocaNaoRegrideNemRepeteEfeitos() {
        List<Long> ids = trocas.solicitar(pedidoId, clienteId, integral(), chave(), CLIENTE_ATOR).stream().map(PedidoTroca::getId).toList();
        LocalDateTime validadoEm = pedido().getValidadoEm(), entregueEm = pedido().getEntregueEm();
        for (String estado : List.of("EM TROCA", "TROCA AUTORIZADA", "TROCADO")) {
            if ("TROCA AUTORIZADA".equals(estado)) ids.forEach(id -> trocas.autorizar(id, ADMIN));
            if ("TROCADO".equals(estado)) ids.forEach(id -> trocas.receber(id, true, ADMIN));
            recarregarPedido(); long quantidadeLogs = logs.count(), quantidadeCupons = cupons.count(); int saldoA = estoque(livroA), saldoB = estoque(livroB);
            assertEquals(estado, pagamentos.validar(pedidoId, ADMIN).getStatus());
            assertEquals(estado, entregas.despachar(pedidoId, ADMIN).getStatus());
            assertEquals(estado, entregas.confirmarEntrega(pedidoId, ADMIN).getStatus());
            assertEquals(estado, recarregarPedido().getStatus()); assertEquals(validadoEm, pedido().getValidadoEm()); assertEquals(entregueEm, pedido().getEntregueEm());
            assertEquals(quantidadeLogs, logs.count()); assertEquals(quantidadeCupons, cupons.count());
            assertEquals(saldoA, estoque(livroA)); assertEquals(saldoB, estoque(livroB));
        }
    }

    @Test
    void rnf0012_auditoriaDeTrocaRegistraAtoresDatasEAlteracoesSemSegredos() {
        long ultimoLog = logs.findAll().stream().mapToLong(LogOperacao::getId).max().orElse(0);
        Long id = solicitarA(1).getId(); trocas.autorizar(id, ADMIN); trocas.receber(id, true, ADMIN); recarregar(id);
        List<LogOperacao> escritos = logs.findAll().stream().filter(l -> l.getId() > ultimoLog).toList();
        assertFalse(escritos.isEmpty()); assertTrue(escritos.stream().anyMatch(l -> CLIENTE_ATOR.equals(l.getUsuario())));
        assertTrue(escritos.stream().anyMatch(l -> ADMIN.equals(l.getUsuario())));
        assertTrue(escritos.stream().anyMatch(l -> l.getDepois().contains("TROCADO")));
        for (LogOperacao log : escritos) {
            assertNotNull(log.getDataHora()); assertNotNull(log.getUsuario()); assertFalse(log.getUsuario().isBlank());
            assertNotNull(log.getAntes()); assertNotNull(log.getDepois()); assertFalse(log.getDepois().isBlank());
            assertNotEquals(log.getAntes(), log.getDepois());
            String texto = log.getAntes() + log.getDepois();
            assertFalse(texto.contains(ACEITO)); assertFalse(texto.contains("Historico@2026"));
            assertFalse(texto.contains("codigoSeguranca")); assertFalse(texto.contains("numeroProtegido"));
        }
    }

    // Intervenção: falha real no campo de auditoria força rollback também do estoque, cupom e estado já alterados.
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void rnf0012_falhaDeLogReverteRecebimentoCupomEReentrada() {
        Long id = new TransactionTemplate(manager).execute(tx -> solicitarA(1).getId()); assertNotNull(id);
        long[] antes = new TransactionTemplate(manager).execute(tx -> new long[]{cupons.count(), entradas.count(), logs.count()}); assertNotNull(antes);
        assertThrows(RuntimeException.class, () -> trocas.receber(id, true, "x".repeat(300)));
        new TransactionTemplate(manager).executeWithoutResult(tx -> {
            PedidoTroca troca = pedidosTroca.findById(id).orElseThrow();
            assertEquals("EM TROCA", troca.getStatus()); assertNull(troca.getRecebidoEm()); assertNull(troca.getCupom()); assertNull(troca.getEntradaEstoque());
            assertEquals(18, estoque(livroA)); assertEquals(antes[0], cupons.count()); assertEquals(antes[1], entradas.count()); assertEquals(antes[2], logs.count());
            assertEquals("ENTREGUE", pedido().getStatus());
        });
    }

    // Intervenção: dois recebimentos reais disputam o mesmo pedido; só um pode produzir crédito e reentrada.
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void rf0044_rf0045_concorrenciaRecebeUmaVezSemDuplicarCreditoOuEstoque() throws Exception {
        Long id = new TransactionTemplate(manager).execute(tx -> solicitarA(1).getId()); assertNotNull(id);
        long[] antes = new TransactionTemplate(manager).execute(tx -> new long[]{cupons.count(), entradas.count()}); assertNotNull(antes);
        CountDownLatch prontas = new CountDownLatch(2), inicio = new CountDownLatch(1); ExecutorService executor = Executors.newFixedThreadPool(2);
        try {
            Callable<Void> tarefa = () -> {
                prontas.countDown(); if (!inicio.await(10, TimeUnit.SECONDS)) throw new AssertionError("Início não liberado.");
                trocas.receber(id, true, ADMIN); return null;
            };
            Future<Void> a = executor.submit(tarefa), b = executor.submit(tarefa);
            assertTrue(prontas.await(10, TimeUnit.SECONDS)); inicio.countDown(); a.get(30, TimeUnit.SECONDS); b.get(30, TimeUnit.SECONDS);
            new TransactionTemplate(manager).executeWithoutResult(tx -> {
                PedidoTroca recebida = pedidosTroca.findById(id).orElseThrow();
                assertEquals("TROCADO", recebida.getStatus()); assertNotNull(recebida.getCupom()); assertNotNull(recebida.getEntradaEstoque());
                assertEquals(antes[0] + 1, cupons.count()); assertEquals(antes[1] + 1, entradas.count()); assertEquals(19, estoque(livroA));
                assertEquals(new BigDecimal("30.00"), recebida.getCupom().getValor());
            });
        } finally { inicio.countDown(); executor.shutdownNow(); assertTrue(executor.awaitTermination(10, TimeUnit.SECONDS)); }
    }

    @Test
    void rf0054_reentradaUsaOrigemAnteriorACompraSemTrocarPeloCustoDeEntradaPosterior() {
        // Intervenção: compra histórica fica entre duas entradas válidas, tornando inequívoca a seleção da origem do retorno.
        pedido().setDataHora(LocalDateTime.now().minusDays(1)); em.flush();
        entrada(livroA, 5, "50.00", LocalDate.now());
        Long id = solicitarA(1).getId(); trocas.receber(id, true, ADMIN); PedidoTroca recebida = recarregar(id);
        assertEquals(new BigDecimal("25.00"), recebida.getEntradaEstoque().getCusto());
        assertEquals(new BigDecimal("50.00"), livros.findById(livroA).orElseThrow().getMaiorCusto());
        assertEquals(24, estoque(livroA)); assertEquals(new BigDecimal("30.00"), recebida.getCupom().getValor());
    }

    @Test
    void rf0042_rf0044_identificadorInexistenteOuAdministradorAusenteNaoEscreve() {
        Long id = solicitarA(1).getId(); long quantidadeLogs = logs.count(), quantidadeCupons = cupons.count();
        assertThrows(IllegalArgumentException.class, () -> trocas.autorizar(Long.MAX_VALUE, ADMIN));
        assertThrows(IllegalArgumentException.class, () -> trocas.receber(Long.MAX_VALUE, false, ADMIN));
        assertThrows(IllegalArgumentException.class, () -> trocas.autorizar(id, " "));
        assertThrows(IllegalArgumentException.class, () -> trocas.receber(id, true, null));
        assertEquals(quantidadeLogs, logs.count()); assertEquals(quantidadeCupons, cupons.count());
        assertEquals("EM TROCA", recarregar(id).getStatus()); assertEquals(18, estoque(livroA));
    }
}
