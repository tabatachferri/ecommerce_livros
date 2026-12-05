package br.com.ecommercelivros;

import br.com.ecommercelivros.form.CartaoForm;
import br.com.ecommercelivros.form.EntradaForm;
import br.com.ecommercelivros.form.LivroForm;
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
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;

import static org.junit.jupiter.api.Assertions.*;

/** Intervenção: RN0037/RN0038/RN0028/RF0053 e RNF0012, com persistência real e operadora simulada isolada. */
@SpringBootTest
@ActiveProfiles("e2e")
@Transactional
class PagamentoServiceTests {
    private static final String ATOR = "teste-pagamento";
    private static final String ACEITO = "4111111111111111";
    private static final String OUTRO_ACEITO = "5555555555554444";
    private static final String RECUSADO = "4000000000000002";
    private static final String INDISPONIVEL = "4000000000009995";

    @Autowired CompraService compras;
    @Autowired PagamentoService pagamentos;
    @Autowired ClienteService clientesService;
    @Autowired ClienteRepository clientes;
    @Autowired LivroRepository livros;
    @Autowired PedidoCompraRepository pedidos;
    @Autowired CupomRepository cupons;
    @Autowired LogOperacaoRepository logs;
    @Autowired TransacaoClienteRepository transacoes;
    @Autowired PlatformTransactionManager manager;
    @Autowired EntityManager em;

    private CarrinhoCompra carrinho;
    private Livro livro;

    // Intervenção: usa serviços de cadastro/entrada; o cenário concorrente confirma estes dados em transação própria.
    @BeforeEach
    void preparar() {
        new TransactionTemplate(manager).executeWithoutResult(tx -> {
            Cliente cliente = clientes.findAll().stream()
                    .filter(c -> "historico@exemplo.com".equals(c.getEmail())).findFirst().orElseThrow();
            livro = novoLivro("Livro de pagamento");
            carrinho = compras.abrir(cliente.getId(), ATOR);
            compras.item(carrinho.getId(), livro.getId(), 1, true, ATOR);
            compras.endereco(carrinho.getId(), clientesService.enderecos(cliente.getId()).getFirst().getId(), null, false, ATOR);
        });
    }

    // Intervenção: cada teste possui ISBN próprio e estoque 20; custo 25 + margem padrão resulta em compra de R$ 40 com frete.
    private Livro novoLivro(String titulo) {
        LivroForm f = new LivroForm();
        f.setTitulo(titulo); f.setAutor("Autor de teste"); f.setCategorias("Literatura"); f.setAno(2026);
        f.setEditora("Editora de teste"); f.setEdicao("1"); f.setIsbn(UUID.randomUUID().toString());
        f.setPaginas(100); f.setSinopse("Livro usado na validação automatizada do pagamento.");
        f.setAltura(new BigDecimal("20")); f.setLargura(new BigDecimal("15"));
        f.setProfundidade(new BigDecimal("2")); f.setPeso(new BigDecimal("0.5"));
        f.setCodigoBarras("123456"); f.setGrupo("Padrao");
        Livro cadastrado = compras.cadastrarLivro(f, ATOR);
        EntradaForm entrada = new EntradaForm(); entrada.setLivroId(cadastrado.getId()); entrada.setQuantidade(20);
        entrada.setCusto(new BigDecimal("25.00")); entrada.setFornecedor("Distribuidora HF"); entrada.setDataEntrada(LocalDate.now());
        compras.entrada(entrada, ATOR);
        return cadastrado;
    }

    // Intervenção: números sintéticos acionam somente os resultados documentados do simulador no perfil e2e.
    private void adicionarCartao(String numero, String valor) {
        adicionarCartao(carrinho.getId(), numero, valor);
    }

    private void adicionarCartao(String carrinhoId, String numero, String valor) {
        CartaoForm form = new CartaoForm(); form.setNumero(numero); form.setNomeImpresso("Cliente de teste");
        form.setBandeira(numero.startsWith("5") ? "Mastercard" : "Visa"); form.setCodigoSeguranca("123");
        compras.cartao(carrinhoId, null, form, false, new BigDecimal(valor), ATOR);
    }

    // Intervenção: cupons são a exceção de preparação direta permitida no enunciado; não reutiliza lotes de outras suítes.
    private Cupom novoCupom(String valor) {
        Cupom cupom = new Cupom(); cupom.setCodigo("TESTE-PAG-" + UUID.randomUUID()); cupom.setTipo("TROCA");
        cupom.setCliente(carrinho.getCliente()); cupom.setValor(new BigDecimal(valor));
        return cupons.saveAndFlush(cupom);
    }

    private PedidoCompra finalizar() {
        PedidoCompra pedido = compras.finalizar(carrinho.getId(), ATOR);
        em.flush();
        return pedido;
    }

    // Intervenção: as consultas após flush/clear conferem valores persistidos, sem depender apenas do objeto retornado.
    private PedidoCompra recarregar(Long id) {
        em.flush(); em.clear();
        return pedidos.findById(id).orElseThrow();
    }

    private long quantidadeLogs(String operacao) {
        return logs.findAll().stream().filter(l -> operacao.equals(l.getOperacao())).count();
    }

    @Test
    void rf0038_rn0028_finalizarMantemProcessamentoSemBaixarEstoque() {
        adicionarCartao(ACEITO, "40.00");
        PedidoCompra pedido = recarregar(finalizar().getId());
        assertEquals("EM PROCESSAMENTO", pedido.getStatus());
        assertFalse(pedido.isEstoqueBaixado());
        assertNull(pedido.getValidadoEm());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
        assertEquals("EM PROCESSAMENTO", transacoes.findByPedidoId(pedido.getId()).orElseThrow().getStatus());
    }

    @Test
    void rn0037_rn0038_rf0053_aceiteAprovaERealizaBaixaExata() {
        adicionarCartao(ACEITO, "40.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        assertEquals("APROVADA", pedido.getStatus());
        assertTrue(pedido.isEstoqueBaixado());
        assertNotNull(pedido.getValidadoEm());
        assertNotNull(pedido.getMensagemValidacao());
        assertFalse(pedido.getMensagemValidacao().isBlank());
        assertTrue(pedido.getOrigemValidacao().toLowerCase(java.util.Locale.ROOT).contains("simulad"));
        assertEquals(19, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0034_rn0037_aprovaSomenteAposAceiteDeTodosOsCartoes() {
        adicionarCartao(ACEITO, "20.00"); adicionarCartao(OUTRO_ACEITO, "20.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        assertEquals("APROVADA", pedido.getStatus());
        assertEquals(2, pedido.getPagamentos().size());
        assertEquals(19, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    // Entrega final: aprovação real do serviço simulado com três cartões distintos e crédito parcial.
    @Test void tresCartoesComCupomAprovamEBaixamEstoqueUmaVez() {
        Cupom cupom=novoCupom("5.00");
        compras.cupons(carrinho.getId(),cupom.getCodigo(),ATOR);
        adicionarCartao(ACEITO,"10.00");adicionarCartao(OUTRO_ACEITO,"10.00");
        adicionarCartao("4012888888881881","15.00");
        Long id=finalizar().getId();
        PedidoCompra pedido=recarregar(pagamentos.validar(id,ATOR).getId());
        assertEquals("APROVADA",pedido.getStatus());assertEquals(3,pedido.getPagamentos().size());
        assertEquals(new BigDecimal("5.00"),pedido.getValorCupons());
        assertEquals(new BigDecimal("35.00"),pedido.getPagamentos().stream().map(PagamentoPedido::getValor).reduce(BigDecimal.ZERO,BigDecimal::add));
        assertTrue(cupons.findById(cupom.getId()).orElseThrow().isUtilizado());
        assertEquals(19,livros.findById(livro.getId()).orElseThrow().getEstoque());
        pagamentos.validar(id,ATOR);em.flush();em.clear();
        assertEquals(19,livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    // Mesmo com três cartões e cupom, uma recusa impede aprovação e baixa parcial.
    @Test void tresCartoesComUmaRecusaNaoBaixamEstoque() {
        Cupom cupom=novoCupom("5.00");compras.cupons(carrinho.getId(),cupom.getCodigo(),ATOR);
        adicionarCartao(ACEITO,"10.00");adicionarCartao("4012888888881881","10.00");adicionarCartao(RECUSADO,"15.00");
        PedidoCompra pedido=recarregar(pagamentos.validar(finalizar().getId(),ATOR).getId());
        assertEquals("REPROVADA",pedido.getStatus());assertFalse(pedido.isEstoqueBaixado());
        assertEquals(20,livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    // Intervenção RF0053: quantidades diferentes em dois livros comprovam a baixa integral de cada item vendido.
    @Test
    void rf0053_aprovacaoBaixaAsQuantidadesDeTodosOsLivros() {
        Livro segundo = novoLivro("Outro livro aprovado");
        compras.item(carrinho.getId(), livro.getId(), 3, false, ATOR);
        compras.item(carrinho.getId(), segundo.getId(), 2, true, ATOR);
        adicionarCartao(ACEITO, "164.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        assertEquals("APROVADA", pedido.getStatus());
        assertEquals(17, livros.findById(livro.getId()).orElseThrow().getEstoque());
        assertEquals(18, livros.findById(segundo.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0038_rn0028_recusaReprovaSemBaixa() {
        adicionarCartao(RECUSADO, "40.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        assertEquals("REPROVADA", pedido.getStatus());
        assertFalse(pedido.isEstoqueBaixado());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
        assertEquals("REPROVADA", transacoes.findByPedidoId(pedido.getId()).orElseThrow().getStatus());
    }

    @Test
    void rn0037_rn0038_umaRecusaEntreVariosCartoesImpedeTodaABaixa() {
        adicionarCartao(ACEITO, "20.00"); adicionarCartao(RECUSADO, "20.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        assertEquals("REPROVADA", pedido.getStatus());
        assertFalse(pedido.isEstoqueBaixado());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0037_indisponibilidadeNaoEquivaleARecusaNemBaixaEstoque() {
        adicionarCartao(INDISPONIVEL, "40.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        assertEquals("EM PROCESSAMENTO", pedido.getStatus());
        assertFalse(pedido.isEstoqueBaixado());
        // Intervenção: a mensagem explica a indisponibilidade intencional da simulação.
        assertTrue(pedido.getMensagemValidacao().contains("cenário de teste"));
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
        assertEquals("EM PROCESSAMENTO", transacoes.findByPedidoId(pedido.getId()).orElseThrow().getStatus());
    }

    // Intervenção RN0037: cartão não divulgado exige nova compra e não altera estoque nem aprova arbitrariamente.
    @Test void cartaoNaoMapeadoRecebeOrientacaoPersistidaSemNumeroCompleto() {
        adicionarCartao("4242424242424242", "40.00");
        PedidoCompra pedido=recarregar(pagamentos.validar(finalizar().getId(),ATOR).getId());
        assertEquals("EM PROCESSAMENTO",pedido.getStatus());
        assertEquals("OPERADORA SIMULADA — ambiente acadêmico",pedido.getOrigemValidacao());
        assertTrue(pedido.getMensagemValidacao().contains("Cartão não previsto na simulação"));
        assertFalse(pedido.getMensagemValidacao().contains("4242424242424242"));
        assertFalse(pedido.isEstoqueBaixado());
        assertEquals(20,livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0035_rn0037_revalidaCupomEPermiteCartaoDeCincoReais() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(ACEITO, "5.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        Cupom utilizado = cupons.findById(cupom.getId()).orElseThrow();
        assertEquals("APROVADA", pedido.getStatus());
        assertEquals(new BigDecimal("5.00"), pedido.getPagamentos().getFirst().getValor());
        assertTrue(utilizado.isUtilizado());
        assertEquals(pedido.getId(), utilizado.getPedidoUtilizacaoId());
    }

    // Intervenção RN0037: a verificação posterior também aceita cupom promocional persistido, além dos de troca.
    @Test
    void rn0037_aprovaPagamentoComCupomPromocionalValido() {
        Cupom cupom = novoCupom("5.00"); cupom.setTipo("PROMOCIONAL"); em.flush();
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(ACEITO, "35.00");
        PedidoCompra pedido = recarregar(pagamentos.validar(finalizar().getId(), ATOR).getId());
        assertEquals("APROVADA", pedido.getStatus());
        assertEquals(new BigDecimal("5.00"), pedido.getValorCupons());
        assertEquals(19, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0037_cupomComValorAlteradoDepoisDaFinalizacaoReprova() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(ACEITO, "5.00");
        Long id = finalizar().getId();
        cupom.setValor(new BigDecimal("34.00")); em.flush();
        PedidoCompra pedido = recarregar(pagamentos.validar(id, ATOR).getId());
        assertEquals("REPROVADA", pedido.getStatus());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0037_cupomNaoLiberadoDepoisDaFinalizacaoReprova() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(ACEITO, "5.00");
        Long id = finalizar().getId();
        cupom.setLiberado(false); em.flush();
        PedidoCompra pedido = recarregar(pagamentos.validar(id, ATOR).getId());
        assertEquals("REPROVADA", pedido.getStatus());
        assertFalse(pedido.isEstoqueBaixado());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0028_recusaDevolveCupomUtilizadoPeloProprioPedido() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(RECUSADO, "5.00");
        Long id = finalizar().getId();
        assertTrue(cupom.isUtilizado()); assertEquals(id, cupom.getPedidoUtilizacaoId());
        pagamentos.validar(id, ATOR); recarregar(id);
        Cupom devolvido = cupons.findById(cupom.getId()).orElseThrow();
        assertFalse(devolvido.isUtilizado()); assertNull(devolvido.getPedidoUtilizacaoId());
        assertTrue(devolvido.isLiberado());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0036_rn0037_somenteCuponsLiberaDiferencaApenasDepoisDaAprovacao() {
        Cupom a = novoCupom("20.00"), b = novoCupom("35.00");
        compras.cupons(carrinho.getId(), a.getCodigo() + "," + b.getCodigo(), ATOR);
        PedidoCompra pedido = finalizar(); Long id = pedido.getId(); Long diferencaId = pedido.getCupomGerado().getId();
        assertEquals(new BigDecimal("15.00"), pedido.getCreditoGerado());
        assertFalse(pedido.getCupomGerado().isLiberado());
        assertEquals(id, pedido.getCupomGerado().getPedidoOrigemId());
        assertTrue(pedido.getPagamentos().isEmpty());
        pedido = recarregar(pagamentos.validar(id, ATOR).getId());
        Cupom diferenca = cupons.findById(diferencaId).orElseThrow();
        assertEquals("APROVADA", pedido.getStatus());
        assertTrue(diferenca.isLiberado()); assertFalse(diferenca.isUtilizado());
        assertEquals(new BigDecimal("15.00"), diferenca.getValor());
        assertEquals(19, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0036_rn0037_reprovacaoNaoDisponibilizaCreditoDuplicado() {
        Cupom a = novoCupom("20.00"), b = novoCupom("35.00");
        compras.cupons(carrinho.getId(), a.getCodigo() + "," + b.getCodigo(), ATOR);
        PedidoCompra pedido = finalizar(); Long id = pedido.getId(), diferencaId = pedido.getCupomGerado().getId();
        b.setLiberado(false); em.flush();
        pedido = recarregar(pagamentos.validar(id, ATOR).getId());
        assertEquals("REPROVADA", pedido.getStatus());
        assertFalse(cupons.findById(a.getId()).orElseThrow().isUtilizado());
        assertFalse(cupons.findById(b.getId()).orElseThrow().isUtilizado());
        assertFalse(cupons.findById(diferencaId).orElseThrow().isLiberado());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0037_reprovacaoNaoLiberaCupomVinculadoAOutroPedido() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(ACEITO, "5.00");
        Long id = finalizar().getId();
        CarrinhoCompra outro = compras.abrir(carrinho.getCliente().getId(), ATOR);
        compras.item(outro.getId(), livro.getId(), 1, true, ATOR);
        compras.endereco(outro.getId(), clientesService.enderecos(carrinho.getCliente().getId()).getFirst().getId(), null, false, ATOR);
        adicionarCartao(outro.getId(), ACEITO, "40.00");
        Long outroPedidoId = compras.finalizar(outro.getId(), ATOR).getId();
        cupom.setPedidoUtilizacaoId(outroPedidoId); em.flush();
        assertEquals("REPROVADA", pagamentos.validar(id, ATOR).getStatus());
        recarregar(id); cupom = cupons.findById(cupom.getId()).orElseThrow();
        assertTrue(cupom.isUtilizado()); assertEquals(outroPedidoId, cupom.getPedidoUtilizacaoId());
    }

    // Intervenção: simula banco anterior ao campo de proprietário; um único uso permite recuperar o vínculo com segurança.
    @Test
    void rn0037_cupomLegadoComUsoUnivocoRecuperaProprietarioEAprova() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(ACEITO, "5.00");
        Long id = finalizar().getId();
        cupom.setPedidoUtilizacaoId(null); em.flush();
        PedidoCompra pedido = recarregar(pagamentos.validar(id, ATOR).getId());
        Cupom recuperado = cupons.findById(cupom.getId()).orElseThrow();
        assertEquals("APROVADA", pedido.getStatus());
        assertTrue(recuperado.isUtilizado()); assertEquals(id, recuperado.getPedidoUtilizacaoId());
        assertEquals(19, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    // Intervenção: a alteração abaixo reproduz dois usos históricos que o cadastro atual normalmente impediria.
    @Test
    void rn0037_cupomLegadoComDoisUsosAtivosBloqueiaRevisaoSemReprovarOuDevolver() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(ACEITO, "5.00");
        Long primeiroId = finalizar().getId();
        cupom.setUtilizado(false); cupom.setPedidoUtilizacaoId(null); em.flush();
        CarrinhoCompra segundo = compras.abrir(carrinho.getCliente().getId(), ATOR);
        compras.item(segundo.getId(), livro.getId(), 1, true, ATOR);
        compras.endereco(segundo.getId(), clientesService.enderecos(carrinho.getCliente().getId()).getFirst().getId(), null, false, ATOR);
        compras.cupons(segundo.getId(), cupom.getCodigo(), ATOR); adicionarCartao(segundo.getId(), ACEITO, "5.00");
        Long segundoId = compras.finalizar(segundo.getId(), ATOR).getId();
        cupom.setPedidoUtilizacaoId(null); em.flush();
        assertThrows(IllegalArgumentException.class, () -> pagamentos.validar(primeiroId, ATOR));
        assertEquals("EM PROCESSAMENTO", pedidos.findById(primeiroId).orElseThrow().getStatus());
        assertEquals("EM PROCESSAMENTO", pedidos.findById(segundoId).orElseThrow().getStatus());
        assertFalse(pedidos.findById(primeiroId).orElseThrow().isEstoqueBaixado());
        assertTrue(cupom.isUtilizado()); assertNull(cupom.getPedidoUtilizacaoId());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    // Intervenção: diferença legada ainda não gasta pode recuperar a origem e só permanece livre após validar a compra.
    @Test
    void rn0036_diferencaLegadaLivreRecuperaOrigemEAprovaSemDuplicarCredito() {
        Cupom a = novoCupom("20.00"), b = novoCupom("35.00");
        compras.cupons(carrinho.getId(), a.getCodigo() + "," + b.getCodigo(), ATOR);
        PedidoCompra pedido = finalizar(); Cupom diferenca = pedido.getCupomGerado();
        Long pedidoId = pedido.getId(), diferencaId = diferenca.getId();
        diferenca.setPedidoOrigemId(null); diferenca.setLiberado(true); em.flush();
        pedido = recarregar(pagamentos.validar(pedidoId, ATOR).getId());
        diferenca = cupons.findById(diferencaId).orElseThrow();
        assertEquals("APROVADA", pedido.getStatus()); assertTrue(pedido.isEstoqueBaixado());
        assertEquals(pedidoId, diferenca.getPedidoOrigemId());
        assertTrue(diferenca.isLiberado()); assertFalse(diferenca.isUtilizado());
        assertEquals(new BigDecimal("15.00"), diferenca.getValor());
        for (Long cupomId : List.of(a.getId(), b.getId())) {
            Cupom original = cupons.findById(cupomId).orElseThrow();
            assertTrue(original.isUtilizado()); assertEquals(pedidoId, original.getPedidoUtilizacaoId());
        }
        assertEquals(19, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    // Intervenção: mesmo uma invalidação posterior de cupom não pode reembolsar originais se a diferença legada já foi gasta.
    @Test
    void rn0036_diferencaLegadaJaUtilizadaImpedeReembolsoDuplicadoNaReprovacao() {
        Cupom a = novoCupom("20.00"), b = novoCupom("35.00");
        compras.cupons(carrinho.getId(), a.getCodigo() + "," + b.getCodigo(), ATOR);
        PedidoCompra pedido = finalizar(); Cupom diferenca = pedido.getCupomGerado();
        diferenca.setPedidoOrigemId(null); diferenca.setLiberado(true); diferenca.setUtilizado(true);
        b.setValor(new BigDecimal("34.00")); em.flush();
        assertThrows(IllegalArgumentException.class, () -> pagamentos.validar(pedido.getId(), ATOR));
        assertEquals("EM PROCESSAMENTO", pedido.getStatus()); assertFalse(pedido.isEstoqueBaixado());
        assertTrue(a.isUtilizado()); assertTrue(b.isUtilizado());
        assertTrue(diferenca.isUtilizado()); assertTrue(diferenca.isLiberado());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rf0053_verificaTodosOsLivrosAntesDeRealizarQualquerBaixa() {
        Livro segundo = novoLivro("Segundo livro da mesma compra");
        compras.item(carrinho.getId(), segundo.getId(), 1, true, ATOR); adicionarCartao(ACEITO, "70.00");
        Long id = finalizar().getId(); segundo.setEstoque(0); em.flush();
        // Intervenção RN0032/RN0044: a revisão confirma a retirada sem exceção que desfaria a liberação das reservas.
        PedidoCompra revisado = pagamentos.validar(id, ATOR);
        assertTrue(revisado.isReservaExpirada());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
        assertEquals(0, livros.findById(segundo.getId()).orElseThrow().getEstoque());
        assertEquals("EM PROCESSAMENTO", pedidos.findById(id).orElseThrow().getStatus());
        assertFalse(pedidos.findById(id).orElseThrow().isEstoqueBaixado());
    }

    @Test
    void rnf0012_aprovacaoAtualizaHistoricoEAuditaSemExporCredenciais() {
        adicionarCartao(ACEITO, "40.00");
        long validacoesAntes = quantidadeLogs("VALIDAR_PAGAMENTO"), baixasAntes = quantidadeLogs("BAIXAR_ESTOQUE");
        long transacoesAntes = transacoes.count();
        Long id = finalizar().getId(); pagamentos.validar(id, ATOR); recarregar(id);
        assertEquals(transacoesAntes + 1, transacoes.count());
        assertEquals("APROVADA", transacoes.findByPedidoId(id).orElseThrow().getStatus());
        assertEquals(validacoesAntes + 1, quantidadeLogs("VALIDAR_PAGAMENTO"));
        assertEquals(baixasAntes + 1, quantidadeLogs("BAIXAR_ESTOQUE"));
        List<LogOperacao> escritos = logs.findAll().stream()
                .filter(l -> ATOR.equals(l.getUsuario()) && List.of("VALIDAR_PAGAMENTO", "BAIXAR_ESTOQUE").contains(l.getOperacao())).toList();
        assertFalse(escritos.isEmpty());
        for (LogOperacao log : escritos) {
            assertNotNull(log.getDataHora()); assertNotNull(log.getAntes()); assertNotNull(log.getDepois());
            assertFalse(log.getAntes().isBlank()); assertFalse(log.getDepois().isBlank());
            String texto = log.getAntes() + log.getDepois();
            assertFalse(texto.contains(ACEITO)); assertFalse(texto.contains("codigoSeguranca"));
            assertFalse(texto.contains("numeroProtegido"));
        }
    }

    @Test
    void rn0028_rnf0012_reenvioAprovadoNaoRepeteBaixaOuAuditoria() {
        adicionarCartao(ACEITO, "40.00"); Long id = finalizar().getId();
        pagamentos.validar(id, ATOR); recarregar(id);
        long quantidadeAntes = logs.count();
        java.time.LocalDateTime validadoEm = pedidos.findById(id).orElseThrow().getValidadoEm();
        PedidoCompra repetido = recarregar(pagamentos.validar(id, ATOR).getId());
        assertEquals("APROVADA", repetido.getStatus()); assertEquals(validadoEm, repetido.getValidadoEm());
        assertEquals(quantidadeAntes, logs.count());
        assertEquals(19, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    @Test
    void rn0038_reenvioReprovadoNaoReprocessaNemGeraNovoCredito() {
        Cupom cupom = novoCupom("35.00");
        compras.cupons(carrinho.getId(), cupom.getCodigo(), ATOR); adicionarCartao(RECUSADO, "5.00");
        Long id = finalizar().getId(); pagamentos.validar(id, ATOR); recarregar(id);
        long quantidadeAntes = logs.count(), cuponsAntes = cupons.count();
        assertEquals("REPROVADA", pagamentos.validar(id, ATOR).getStatus()); recarregar(id);
        assertEquals(quantidadeAntes, logs.count()); assertEquals(cuponsAntes, cupons.count());
        assertFalse(cupons.findById(cupom.getId()).orElseThrow().isUtilizado());
        assertEquals(20, livros.findById(livro.getId()).orElseThrow().getEstoque());
    }

    // Intervenção: duas threads e duas transações disputam o mesmo exemplar; não usa a transação reversível do teste.
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void rn0028_rf0053_concorrenciaNaoAprovaDuasComprasDoUltimoExemplar() throws Exception {
        long[] ids = new TransactionTemplate(manager).execute(tx -> {
            adicionarCartao(ACEITO, "40.00"); Long primeiro = finalizar().getId();
            CarrinhoCompra segundo = compras.abrir(carrinho.getCliente().getId(), ATOR);
            compras.item(segundo.getId(), livro.getId(), 1, true, ATOR);
            compras.endereco(segundo.getId(), clientesService.enderecos(carrinho.getCliente().getId()).getFirst().getId(), null, false, ATOR);
            adicionarCartao(segundo.getId(), OUTRO_ACEITO, "40.00");
            Long outro = compras.finalizar(segundo.getId(), ATOR).getId();
            livros.findById(livro.getId()).orElseThrow().setEstoque(1);
            return new long[]{primeiro, outro};
        });
        assertNotNull(ids);
        CountDownLatch prontas = new CountDownLatch(2), inicio = new CountDownLatch(1);
        ExecutorService executor = Executors.newFixedThreadPool(2);
        try {
            Future<String> a = executor.submit(() -> validarConcorrentemente(ids[0], prontas, inicio));
            Future<String> b = executor.submit(() -> validarConcorrentemente(ids[1], prontas, inicio));
            assertTrue(prontas.await(10, TimeUnit.SECONDS)); inicio.countDown();
            List<String> resultados = List.of(a.get(30, TimeUnit.SECONDS), b.get(30, TimeUnit.SECONDS));
            assertEquals(1L, resultados.stream().filter("APROVADA"::equals).count());
            assertEquals(1L, resultados.stream().filter("SEM_ESTOQUE"::equals).count());
            new TransactionTemplate(manager).executeWithoutResult(tx -> {
                assertEquals(0, livros.findById(livro.getId()).orElseThrow().getEstoque());
                List<PedidoCompra> disputados = pedidos.findAllById(List.of(ids[0], ids[1]));
                assertEquals(1L, disputados.stream().filter(p -> "APROVADA".equals(p.getStatus()) && p.isEstoqueBaixado()).count());
                assertEquals(1L, disputados.stream().filter(p -> "EM PROCESSAMENTO".equals(p.getStatus()) && !p.isEstoqueBaixado()).count());
            });
        } finally {
            // Intervenção: libera eventuais tarefas ainda aguardando e encerra os executores mesmo em falha de asserção.
            inicio.countDown(); executor.shutdownNow();
            assertTrue(executor.awaitTermination(10, TimeUnit.SECONDS));
        }
    }

    private String validarConcorrentemente(Long pedidoId, CountDownLatch prontas, CountDownLatch inicio) throws InterruptedException {
        prontas.countDown();
        if (!inicio.await(10, TimeUnit.SECONDS)) throw new AssertionError("Início concorrente não foi liberado.");
        try {
            // Intervenção: ausência de saldo após redução externa preserva EM PROCESSAMENTO com reserva retirada.
            PedidoCompra resultado = pagamentos.validar(pedidoId, ATOR + "-concorrente");
            return resultado.isReservaExpirada() ? "SEM_ESTOQUE" : resultado.getStatus();
        } catch (IllegalArgumentException semEstoque) {
            return "SEM_ESTOQUE";
        }
    }
}

