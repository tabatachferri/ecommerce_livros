package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.LogOperacao;
import br.com.ecommercelivros.model.PedidoCompra;
import br.com.ecommercelivros.model.TransacaoCliente;
import br.com.ecommercelivros.repository.LogOperacaoRepository;
import br.com.ecommercelivros.repository.PedidoCompraRepository;
import br.com.ecommercelivros.repository.TransacaoClienteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Objects;

/** Intervenção RF0039/RF0040 e RN0039/RN0040: avança a venda inteira sem novos efeitos financeiros ou de estoque. */
@Service
@Transactional
public class EntregaService {
    private final PedidoCompraRepository pedidos;
    private final TransacaoClienteRepository transacoes;
    private final LogOperacaoRepository logs;

    public EntregaService(PedidoCompraRepository pedidos, TransacaoClienteRepository transacoes,
                         LogOperacaoRepository logs) {
        this.pedidos = pedidos; this.transacoes = transacoes; this.logs = logs;
    }

    public PedidoCompra despachar(Long id, String administrador) {
        PedidoCompra pedido = bloquear(id, administrador);
        // Intervenção: duplo clique/reenvio atrasado não repete o despacho nem regride uma compra entregue.
        // Intervenção RN0041/RN0042: reenvio de despacho após a troca preserva o avanço já registrado na compra.
        if (java.util.List.of("EM TRANSPORTE", "ENTREGUE", "EM TROCA", "TROCA AUTORIZADA", "TROCADO").contains(pedido.getStatus())) return pedido;
        exigir("APROVADA".equals(pedido.getStatus()), "Somente pedidos APROVADA podem ser despachados (RF0039/RN0039).");
        String antes = resumo(pedido);
        pedido.setStatus("EM TRANSPORTE");
        pedido.setDespachadoEm(LocalDateTime.now());
        atualizarHistorico(pedido, administrador);
        registrar(administrador, "DESPACHAR_PEDIDO", pedido.getId(), antes, resumo(pedido));
        return pedido;
    }

    public PedidoCompra confirmarEntrega(Long id, String administrador) {
        PedidoCompra pedido = bloquear(id, administrador);
        // Intervenção: confirmação repetida preserva a primeira data e a quantidade de operações auditadas.
        // Intervenção: uma compra que avançou para troca já teve sua entrega confirmada; não se recria essa data.
        if (java.util.List.of("ENTREGUE", "EM TROCA", "TROCA AUTORIZADA", "TROCADO").contains(pedido.getStatus())) return pedido;
        exigir("EM TRANSPORTE".equals(pedido.getStatus()), "Somente pedidos EM TRANSPORTE podem ter a entrega confirmada (RF0040/RN0040).");
        String antes = resumo(pedido);
        pedido.setStatus("ENTREGUE");
        pedido.setEntregueEm(LocalDateTime.now());
        atualizarHistorico(pedido, administrador);
        registrar(administrador, "CONFIRMAR_ENTREGA", pedido.getId(), antes, resumo(pedido));
        return pedido;
    }

    private PedidoCompra bloquear(Long id, String administrador) {
        // Intervenção: o controlador fornece a identidade da sessão administrativa, nunca um nome enviado no formulário.
        exigir(administrador != null && !administrador.isBlank(), "Administrador não identificado.");
        // Intervenção: o bloqueio serializa comandos concorrentes; status, histórico e log confirmam ou revertem juntos.
        return pedidos.bloquear(id).orElseThrow(() -> new IllegalArgumentException("Pedido não encontrado."));
    }

    private void atualizarHistorico(PedidoCompra pedido, String administrador) {
        TransacaoCliente transacao = transacoes.findByPedidoId(pedido.getId()).orElseGet(() -> {
            // Intervenção: reconcilia somente histórico legado inequívoco do mesmo cliente e número exato do pedido.
            var legadas = transacoes.findByClienteIdOrderByDataHoraDesc(pedido.getCliente().getId()).stream()
                    .filter(t -> t.getPedido() == null && ("Pedido #" + pedido.getId()).equals(t.getDescricao())).toList();
            exigir(legadas.size() <= 1, "Histórico deste pedido exige conferência: há registros duplicados.");
            if (!legadas.isEmpty()) return legadas.getFirst();
            TransacaoCliente nova = new TransacaoCliente();
            nova.setCliente(pedido.getCliente()); nova.setDataHora(pedido.getDataHora());
            nova.setValor(pedido.getTotal()); nova.setDescricao("Pedido #" + pedido.getId());
            return nova;
        });
        exigir(Objects.equals(transacao.getCliente().getId(), pedido.getCliente().getId()),
                "Histórico deste pedido pertence a outro cliente; confira os registros.");
        String antes = "status=" + transacao.getStatus() + "; pedido="
                + (transacao.getPedido() == null ? "nenhum" : transacao.getPedido().getId());
        transacao.setPedido(pedido); transacao.setStatus(pedido.getStatus());
        transacoes.save(transacao);
        // Intervenção RNF0012: registra também a escrita no histórico, sem criar outra venda ou alterar o ranking.
        registrar(administrador, "ATUALIZAR_TRANSACAO_CLIENTE", pedido.getId(), antes,
                "cliente=" + pedido.getCliente().getId() + "; status=" + pedido.getStatus() + "; pedido=" + pedido.getId());
    }

    private String resumo(PedidoCompra pedido) {
        return "pedido=" + pedido.getId() + "; status=" + pedido.getStatus()
                + "; despachadoEm=" + pedido.getDespachadoEm() + "; entregueEm=" + pedido.getEntregueEm();
    }

    private void registrar(String administrador, String operacao, Long pedidoId, String antes, String depois) {
        // Intervenção RNF0012: auditoria na mesma transação inclui data/hora, responsável e dados alterados, sem cartão/senha.
        LogOperacao log = new LogOperacao(); log.setDataHora(LocalDateTime.now()); log.setUsuario(administrador);
        log.setOperacao(operacao); log.setReferencia(pedidoId.toString()); log.setAntes(antes); log.setDepois(depois);
        logs.save(log);
    }

    private void exigir(boolean condicao, String mensagem) {
        if (!condicao) throw new IllegalArgumentException(mensagem);
    }
}
