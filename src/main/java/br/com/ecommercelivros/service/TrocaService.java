package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

/** Intervenção RF0041–RF0045/RF0054: troca por unidades, autorização notificada e recebimento atômico.
 * Valores vêm da venda registrada; o navegador não escolhe crédito, fornecedor, custo nem status. */
@Service
@Transactional
public class TrocaService {
    private static final String EM_TROCA = "EM TROCA";
    private static final String AUTORIZADA = "TROCA AUTORIZADA";
    private static final String TROCADO = "TROCADO";
    private final ReservaCarrinhoService reservas;
    private final PedidoCompraRepository pedidos;
    private final PedidoTrocaRepository trocas;
    private final ItemPedidoRepository itens;
    private final NotificacaoTrocaRepository notificacoes;
    private final LivroRepository livros;
    private final EntradaEstoqueRepository entradas;
    private final CupomRepository cupons;
    private final TransacaoClienteRepository transacoes;
    private final LogOperacaoRepository logs;
    private final EntityManager em;

    public TrocaService(ReservaCarrinhoService reservas, PedidoCompraRepository pedidos,
                        PedidoTrocaRepository trocas, ItemPedidoRepository itens,
                        NotificacaoTrocaRepository notificacoes, LivroRepository livros,
                        EntradaEstoqueRepository entradas, CupomRepository cupons,
                        TransacaoClienteRepository transacoes, LogOperacaoRepository logs, EntityManager em) {
        this.reservas = reservas; this.pedidos = pedidos; this.trocas = trocas; this.itens = itens;
        this.notificacoes = notificacoes; this.livros = livros; this.entradas = entradas;
        this.cupons = cupons; this.transacoes = transacoes; this.logs = logs; this.em = em;
    }

    public List<PedidoTroca> solicitar(Long pedidoId, Long clienteId, Map<Long, Integer> quantidades,
                                     String chave, String ator) {
        reservas.bloquear();
        identificar(ator);
        PedidoCompra pedido = bloquearCompra(pedidoId);
        // Intervenção RN0043: a identidade vem do contexto do cliente, e a associação é reconferida no servidor.
        exigir(clienteId != null && Objects.equals(clienteId, pedido.getCliente().getId()),
                "Esta compra não pertence ao cliente da sessão.");
        String chaveValida = validarChave(chave);
        List<ItemPedido> vendidos = itens.findByPedidoIdOrderByIdAsc(pedidoId);
        Map<Long, ItemPedido> porId = new TreeMap<>();
        for (ItemPedido item : vendidos) porId.put(item.getId(), item);
        Map<Long, Integer> selecionados = selecionar(quantidades, porId);

        // Intervenção: o mesmo formulário pode ser reenviado depois da autorização/recebimento sem duplicar unidades ou crédito.
        List<PedidoTroca> anteriores = trocas.findByChaveSolicitacaoOrderByIdAsc(chaveValida);
        if (!anteriores.isEmpty()) {
            Map<Long, Integer> original = new TreeMap<>();
            for (PedidoTroca troca : anteriores) {
                exigir(Objects.equals(troca.getPedidoCompra().getId(), pedidoId),
                        "A chave desta solicitação já pertence a outra compra.");
                original.put(troca.getItemPedido().getId(), troca.getQuantidade());
            }
            exigir(original.equals(selecionados), "O reenvio da solicitação contém itens ou quantidades diferentes.");
            return anteriores;
        }

        exigir("ENTREGUE".equals(pedido.getStatus()), "Somente compras ENTREGUE permitem solicitar troca (RN0043).");
        Map<Long, Integer> disponiveis = saldo(pedido);
        for (var escolha : selecionados.entrySet()) {
            exigir(escolha.getValue() <= disponiveis.getOrDefault(escolha.getKey(), 0),
                    "Quantidade de troca superior às unidades ainda disponíveis deste item.");
            exigir(porId.get(escolha.getKey()).getPrecoUnitario() != null
                    && porId.get(escolha.getKey()).getPrecoUnitario().signum() > 0,
                    "O preço histórico do item exige conferência antes da troca.");
        }
        List<PedidoTroca> criadas = new ArrayList<>();
        LocalDateTime momento = LocalDateTime.now();
        for (var escolha : selecionados.entrySet()) {
            PedidoTroca troca = new PedidoTroca(); troca.setPedidoCompra(pedido);
            troca.setItemPedido(porId.get(escolha.getKey())); troca.setQuantidade(escolha.getValue());
            troca.setStatus(EM_TROCA); troca.setSolicitadoEm(momento); troca.setChaveSolicitacao(chaveValida);
            trocas.saveAndFlush(troca); criadas.add(troca);
            registrar(ator, "SOLICITAR_TROCA", troca.getId().toString(), "", resumo(troca));
        }
        atualizarEstadoIntegral(pedido, ator);
        return criadas;
    }

    public PedidoTroca autorizar(Long trocaId, String administrador) {
        PedidoTroca troca = bloquearTroca(trocaId, administrador);
        // Intervenção RN0046: a mensagem já persistida não é enviada novamente ao repetir a autorização.
        if (AUTORIZADA.equals(troca.getStatus()) || TROCADO.equals(troca.getStatus())) return troca;
        exigir(EM_TROCA.equals(troca.getStatus()), "Somente solicitações EM TROCA podem ser autorizadas.");
        String antes = resumo(troca);
        troca.setStatus(AUTORIZADA); troca.setAutorizadoEm(LocalDateTime.now());
        NotificacaoTroca notificacao = new NotificacaoTroca(); notificacao.setTroca(troca);
        notificacao.setCliente(troca.getPedidoCompra().getCliente()); notificacao.setDataHora(troca.getAutorizadoEm());
        notificacao.setMensagem("A troca #" + troca.getId() + " da compra #" + troca.getPedidoCompra().getId()
                + " foi autorizada. Envie o produto para o estabelecimento.");
        notificacoes.save(notificacao);
        registrar(administrador, "NOTIFICAR_AUTORIZACAO_TROCA", troca.getId().toString(), "",
                "cliente=" + notificacao.getCliente().getId() + "; mensagem=" + notificacao.getMensagem());
        registrar(administrador, "AUTORIZAR_TROCA", troca.getId().toString(), antes, resumo(troca));
        atualizarEstadoIntegral(troca.getPedidoCompra(), administrador);
        return troca;
    }

    public PedidoTroca receber(Long trocaId, boolean retornarEstoque, String administrador) {
        PedidoTroca troca = bloquearTroca(trocaId, administrador);
        // Intervenção RF0044/RF0045: a primeira decisão é definitiva; reenvio igual não reemite cupom nem repete entrada.
        if (TROCADO.equals(troca.getStatus())) {
            exigir(Objects.equals(troca.getRetornarEstoque(), retornarEstoque),
                    "Esta troca já foi recebida com outra decisão de retorno ao estoque.");
            return troca;
        }
        // Intervenção: o DRS cita EM TROCA no recebimento; aceita também a autorização sem criar uma pré-condição nova.
        exigir(EM_TROCA.equals(troca.getStatus()) || AUTORIZADA.equals(troca.getStatus()),
                "Somente solicitações EM TROCA ou TROCA AUTORIZADA podem ser recebidas.");
        exigir(troca.getCupom() == null && troca.getEntradaEstoque() == null,
                "O recebimento desta troca possui vínculos anteriores e exige conferência.");
        BigDecimal credito = troca.getValorCredito().setScale(2, RoundingMode.UNNECESSARY);
        exigir(troca.getQuantidade() > 0 && credito.signum() > 0, "Valor ou quantidade histórica da troca inválidos.");
        Livro livro = null;
        EntradaEstoque origem = null;
        int novoSaldo = 0;
        if (retornarEstoque) {
            // Intervenção RF0054: uma entrada concorrente deve aparecer no saldo bloqueado antes de acrescentar as unidades devolvidas.
            livro = livros.bloquear(troca.getItemPedido().getLivroId())
                    .orElseThrow(() -> new IllegalArgumentException("Livro da troca não encontrado para retorno ao estoque."));
            em.refresh(livro, LockModeType.PESSIMISTIC_WRITE);
            exigir(troca.getPedidoCompra().getDataHora() != null, "A data da compra exige conferência para a reentrada.");
            origem = entradas.findFirstByLivroIdAndDataEntradaLessThanEqualOrderByDataEntradaDescIdDesc(
                    livro.getId(), troca.getPedidoCompra().getDataHora().toLocalDate())
                    .orElseThrow(() -> new IllegalArgumentException("Não há entrada de origem com custo e fornecedor para esta reentrada."));
            exigir(origem.getCusto() != null && origem.getCusto().signum() > 0 && origem.getFornecedor() != null,
                    "A entrada de origem exige conferência de custo e fornecedor.");
            novoSaldo = Math.addExact(livro.getEstoque(), troca.getQuantidade());
        }

        String antes = resumo(troca);
        if (retornarEstoque) {
            String antesEstoque = "livro=" + livro.getId() + "; estoque=" + livro.getEstoque() + "; maiorCusto=" + livro.getMaiorCusto();
            EntradaEstoque entrada = new EntradaEstoque(); entrada.setLivro(livro); entrada.setQuantidade(troca.getQuantidade());
            entrada.setCusto(origem.getCusto()); entrada.setFornecedor(origem.getFornecedor()); entrada.setDataEntrada(LocalDate.now());
            entradas.saveAndFlush(entrada); troca.setEntradaEstoque(entrada);
            livro.setEstoque(novoSaldo); livro.setMaiorCusto(livro.getMaiorCusto().max(origem.getCusto()));
            registrar(administrador, "REENTRADA_ESTOQUE_TROCA", troca.getId().toString(), "",
                    "entrada=" + entrada.getId() + "; origem=" + origem.getId() + "; livro=" + livro.getId()
                            + "; quantidade=" + entrada.getQuantidade() + "; custo=" + entrada.getCusto()
                            + "; fornecedor=" + entrada.getFornecedor().getNome() + "; data=" + entrada.getDataEntrada());
            registrar(administrador, "ATUALIZAR_ESTOQUE_TROCA", livro.getId().toString(), antesEstoque,
                    "livro=" + livro.getId() + "; estoque=" + livro.getEstoque() + "; maiorCusto=" + livro.getMaiorCusto()
                            + "; troca=" + troca.getId());
        }
        Cupom cupom = new Cupom(); cupom.setCodigo("TROCA-" + UUID.randomUUID()); cupom.setTipo("TROCA");
        cupom.setCliente(troca.getPedidoCompra().getCliente()); cupom.setValor(credito); cupom.setLiberado(true);
        cupom.setPedidoOrigemId(troca.getPedidoCompra().getId()); cupons.saveAndFlush(cupom);
        troca.setCupom(cupom); troca.setRetornarEstoque(retornarEstoque);
        troca.setRecebidoEm(LocalDateTime.now()); troca.setStatus(TROCADO);
        registrar(administrador, "GERAR_CUPOM_TROCA", troca.getId().toString(), "",
                "codigo=" + cupom.getCodigo() + "; cliente=" + cupom.getCliente().getId()
                        + "; valor=" + credito + "; pedidoOrigem=" + cupom.getPedidoOrigemId() + "; liberado=true");
        registrar(administrador, "RECEBER_TROCA", troca.getId().toString(), antes, resumo(troca));
        atualizarEstadoIntegral(troca.getPedidoCompra(), administrador);
        return troca;
    }

    @Transactional(readOnly=true)
    public List<PedidoTroca> listar() { return trocas.findAll(Sort.by(Sort.Direction.DESC, "id")); }
    @Transactional(readOnly=true)
    public List<PedidoTroca> doCliente(Long clienteId) { return trocas.findByPedidoCompraClienteIdOrderByIdDesc(clienteId); }
    @Transactional(readOnly=true)
    public List<NotificacaoTroca> notificacoesDoCliente(Long clienteId) { return notificacoes.findByClienteIdOrderByIdDesc(clienteId); }

    @Transactional(readOnly=true)
    public Map<Long, Integer> saldo(PedidoCompra pedido) {
        // Intervenção: solicitações anteriores consomem o saldo em qualquer estado; autorização/recebimento não recriam unidades elegíveis.
        Map<Long, Long> comprometidas = new HashMap<>();
        for (PedidoTroca troca : trocas.findByPedidoCompraIdOrderByIdAsc(pedido.getId()))
            comprometidas.merge(troca.getItemPedido().getId(), (long) troca.getQuantidade(), Math::addExact);
        Map<Long, Integer> saldo = new LinkedHashMap<>();
        for (ItemPedido item : itens.findByPedidoIdOrderByIdAsc(pedido.getId()))
            saldo.put(item.getId(), (int) Math.max(0L, (long) item.getQuantidade() - comprometidas.getOrDefault(item.getId(), 0L)));
        return saldo;
    }

    private PedidoCompra bloquearCompra(Long id) {
        exigir(id != null, "Compra não informada.");
        PedidoCompra pedido = pedidos.bloquear(id).orElseThrow(() -> new IllegalArgumentException("Compra não encontrada."));
        // Intervenção: leitura anterior de tela ou da troca não pode mascarar uma transição confirmada por outra operação.
        em.refresh(pedido, LockModeType.PESSIMISTIC_WRITE);
        return pedido;
    }

    private PedidoTroca bloquearTroca(Long id, String administrador) {
        reservas.bloquear(); identificar(administrador);
        exigir(id != null, "Troca não informada.");
        PedidoTroca referencia = trocas.findById(id).orElseThrow(() -> new IllegalArgumentException("Troca não encontrada."));
        // Intervenção: a ordem global → compra → troca é fixa, inclusive ao receber unidades de itens diferentes da mesma compra.
        PedidoCompra pedido = bloquearCompra(referencia.getPedidoCompra().getId());
        PedidoTroca troca = trocas.bloquear(id).orElseThrow(() -> new IllegalArgumentException("Troca não encontrada."));
        em.refresh(troca, LockModeType.PESSIMISTIC_WRITE);
        exigir(Objects.equals(pedido.getId(), troca.getPedidoCompra().getId()), "A origem da troca exige conferência.");
        return troca;
    }

    private Map<Long, Integer> selecionar(Map<Long, Integer> quantidades, Map<Long, ItemPedido> vendidos) {
        exigir(quantidades != null && !quantidades.isEmpty(), "Selecione ao menos um item para troca.");
        Map<Long, Integer> selecionados = new TreeMap<>();
        for (var quantidade : quantidades.entrySet()) {
            exigir(quantidade.getKey() != null && vendidos.containsKey(quantidade.getKey()),
                    "Item de troca não pertence à compra informada.");
            exigir(quantidade.getValue() != null && quantidade.getValue() >= 0, "Informe quantidades de troca não negativas.");
            if (quantidade.getValue() > 0) selecionados.put(quantidade.getKey(), quantidade.getValue());
        }
        exigir(!selecionados.isEmpty(), "Selecione ao menos um item para troca.");
        return selecionados;
    }

    private String validarChave(String chave) {
        try {
            UUID identificador = UUID.fromString(chave == null ? "" : chave);
            exigir(identificador.toString().equalsIgnoreCase(chave), "Chave de solicitação inválida. Abra o formulário novamente.");
            return identificador.toString();
        } catch (IllegalArgumentException exception) {
            throw new IllegalArgumentException("Chave de solicitação inválida. Abra o formulário novamente.");
        }
    }

    private void atualizarEstadoIntegral(PedidoCompra pedido, String ator) {
        List<ItemPedido> vendidos = itens.findByPedidoIdOrderByIdAsc(pedido.getId());
        List<PedidoTroca> registradas = trocas.findByPedidoCompraIdOrderByIdAsc(pedido.getId());
        Map<Long, Long> solicitadas = new HashMap<>();
        for (PedidoTroca troca : registradas)
            solicitadas.merge(troca.getItemPedido().getId(), (long) troca.getQuantidade(), Math::addExact);
        boolean integral = !vendidos.isEmpty() && vendidos.stream()
                .allMatch(i -> solicitadas.getOrDefault(i.getId(), 0L) >= i.getQuantidade());
        String novo = "ENTREGUE";
        if (integral) {
            if (registradas.stream().allMatch(t -> TROCADO.equals(t.getStatus()))) novo = TROCADO;
            else if (registradas.stream().allMatch(t -> AUTORIZADA.equals(t.getStatus()) || TROCADO.equals(t.getStatus()))) novo = AUTORIZADA;
            else novo = EM_TROCA;
        }
        // Intervenção RN0041/RN0042: parcial mantém o estado da venda; integral acompanha o menor avanço de todas as suas unidades.
        if (Objects.equals(pedido.getStatus(), novo)) return;
        String antes = "status=" + pedido.getStatus();
        pedido.setStatus(novo);
        atualizarHistorico(pedido, ator);
        registrar(ator, "ATUALIZAR_ESTADO_COMPRA_TROCA", pedido.getId().toString(), antes, "status=" + novo);
    }

    private void atualizarHistorico(PedidoCompra pedido, String ator) {
        TransacaoCliente transacao = transacoes.findByPedidoId(pedido.getId()).orElseGet(() -> {
            // Intervenção: reaproveita somente histórico legado inequívoco, sem somar uma segunda compra ao cliente.
            List<TransacaoCliente> candidatas = transacoes.findByClienteIdOrderByDataHoraDesc(pedido.getCliente().getId()).stream()
                    .filter(t -> t.getPedido() == null && ("Pedido #" + pedido.getId()).equals(t.getDescricao())).toList();
            exigir(candidatas.size() <= 1, "O histórico da compra possui registros ambíguos e exige conferência.");
            if (!candidatas.isEmpty()) return candidatas.getFirst();
            TransacaoCliente nova = new TransacaoCliente(); nova.setCliente(pedido.getCliente());
            nova.setDataHora(pedido.getDataHora()); nova.setDescricao("Pedido #" + pedido.getId()); nova.setValor(pedido.getTotal());
            return nova;
        });
        exigir(Objects.equals(transacao.getCliente().getId(), pedido.getCliente().getId()),
                "O histórico da compra pertence a outro cliente e exige conferência.");
        String antes = "status=" + transacao.getStatus();
        transacao.setPedido(pedido); transacao.setStatus(pedido.getStatus()); transacoes.save(transacao);
        registrar(ator, "ATUALIZAR_TRANSACAO_CLIENTE", pedido.getId().toString(), antes,
                "cliente=" + pedido.getCliente().getId() + "; status=" + pedido.getStatus());
    }

    private String resumo(PedidoTroca troca) {
        return "troca=" + troca.getId() + "; compra=" + troca.getPedidoCompra().getId() + "; item=" + troca.getItemPedido().getId()
                + "; quantidade=" + troca.getQuantidade() + "; status=" + troca.getStatus()
                + "; solicitadoEm=" + troca.getSolicitadoEm() + "; autorizadoEm=" + troca.getAutorizadoEm()
                + "; recebidoEm=" + troca.getRecebidoEm() + "; retornarEstoque=" + troca.getRetornarEstoque()
                + "; cupom=" + (troca.getCupom() == null ? "nenhum" : troca.getCupom().getCodigo())
                + "; entrada=" + (troca.getEntradaEstoque() == null ? "nenhuma" : troca.getEntradaEstoque().getId())
                + "; chave=" + troca.getChaveSolicitacao();
    }

    private void registrar(String ator, String operacao, String referencia, String antes, String depois) {
        // Intervenção RNF0012: a auditoria participa da mesma transação que cupom, reentrada, notificação e mudança de estado.
        LogOperacao log = new LogOperacao(); log.setDataHora(LocalDateTime.now()); log.setUsuario(ator);
        log.setOperacao(operacao); log.setReferencia(referencia); log.setAntes(antes); log.setDepois(depois); logs.save(log);
    }
    private void identificar(String ator) { exigir(ator != null && !ator.isBlank(), "Responsável pela operação não identificado."); }
    private void exigir(boolean condicao, String mensagem) { if (!condicao) throw new IllegalArgumentException(mensagem); }
}
