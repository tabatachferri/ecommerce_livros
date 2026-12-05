package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.*;

/** Intervenção RN0032/RN0044/RN0045/RNF0042: controla bloqueios temporários sem baixar estoque físico.
 * A linha de controle no banco é a primeira trava de qualquer escrita de carrinho ou pagamento. */
@Service
@Transactional
public class ReservaCarrinhoService {
    private static final Duration ANTECEDENCIA_AVISO = Duration.ofMinutes(5);
    private final ControleReservaRepository controle;
    private final ItemCarrinhoRepository itens;
    private final CarrinhoCompraRepository carrinhos;
    private final PedidoCompraRepository pedidos;
    private final LivroRepository livros;
    private final CupomRepository cupons;
    private final LogOperacaoRepository logs;
    private final EntityManager em;
    private final Clock clock;
    private final Duration prazo;

    public ReservaCarrinhoService(ControleReservaRepository controle, ItemCarrinhoRepository itens,
                                  CarrinhoCompraRepository carrinhos, PedidoCompraRepository pedidos,
                                  LivroRepository livros, CupomRepository cupons, LogOperacaoRepository logs,
                                  EntityManager em, Clock clock,
                                  @Value("${livraria.carrinho.prazo:PT30M}") Duration prazo) {
        // Intervenção: cinco minutos é o aviso definido pelo DRS; o tempo total permanece um parâmetro da aplicação.
        if (prazo == null || prazo.compareTo(ANTECEDENCIA_AVISO) < 0)
            throw new IllegalArgumentException("O prazo do carrinho deve permitir o aviso de cinco minutos (RN0044).");
        this.controle = controle; this.itens = itens; this.carrinhos = carrinhos; this.pedidos = pedidos;
        this.livros = livros; this.cupons = cupons; this.logs = logs; this.em = em; this.clock = clock; this.prazo = prazo;
    }

    public void bloquear() {
        // Intervenção: o mutex é compartilhado por todos os processos; uma falha de configuração não deve liberar vendas sem controle.
        controle.bloquear().orElseThrow(() -> new IllegalStateException("Controle de reservas não inicializado."));
    }

    public Duration getPrazo() { return prazo; }

    public void renovar(CarrinhoCompra carrinho) {
        bloquear();
        // Intervenção RN0044: somente a inclusão bem-sucedida chama este método, inclusive ao acrescentar o mesmo produto.
        renovarDatas(carrinho, agora());
    }

    private void renovarDatas(CarrinhoCompra carrinho, LocalDateTime momento) {
        carrinho.setUltimaInclusaoEm(momento);
        carrinho.setBloqueioAte(momento.plus(prazo));
        carrinho.setExpirado(false);
        carrinho.setAvisoReserva(null);
    }

    @Transactional(readOnly=true)
    public int disponivel(Livro livro, String carrinhoExcluido) {
        // Intervenção: a própria quota efetivamente coberta volta ao limite de edição; bloqueios vencidos não prendem saldo.
        // Na redução externa, ignora a parte sem cobertura das reservas posteriores sem permitir vender duas vezes o mesmo exemplar.
        int fisico = Math.max(0, livro.getEstoque());
        int ocupado = 0, propria = 0;
        for (ItemCarrinhoRepository.SaldoReserva saldo : itens.saldosValidos(livro.getId(), agora())) {
            int efetiva = Math.min(saldo.getQuantidade(), fisico - ocupado);
            ocupado += efetiva;
            if (Objects.equals(carrinhoExcluido, saldo.getCarrinhoId())) propria += efetiva;
        }
        return fisico - ocupado + propria;
    }

    public boolean revisar(CarrinhoCompra carrinho, String ator) {
        bloquear();
        return revisarBloqueado(carrinho, ator);
    }

    private boolean revisarBloqueado(CarrinhoCompra carrinho, String ator) {
        PedidoCompra pedido = carrinho.isFinalizado()
                ? pedidos.findByCarrinhoId(carrinho.getId()).orElse(null) : null;
        // Intervenção: compras definitivas já consumiram ou liberaram o bloqueio; o relógio não desfaz sua conclusão.
        if (carrinho.isFinalizado() && (pedido == null || !"EM PROCESSAMENTO".equals(pedido.getStatus()))) return false;
        if (pedido != null && pedido.isReservaExpirada()) return false;
        List<ItemCarrinho> ativos = carrinho.getItensAtivos();
        if (ativos.isEmpty()) return false;
        LocalDateTime momento = agora();
        boolean alterou = false;
        if (carrinho.getBloqueioAte() == null && carrinho.getUltimaInclusaoEm() != null) {
            // Intervenção: metadado parcial de um carrinho novo não pode ganhar outro prazo como se fosse cadastro antigo.
            String antes = resumo(carrinho);
            carrinho.setBloqueioAte(carrinho.getUltimaInclusaoEm().plus(prazo));
            registrar(ator, "RECUPERAR_PRAZO_RESERVA", carrinho.getId(), antes, resumo(carrinho));
            alterou = true;
        }
        if (carrinho.getBloqueioAte() != null && !momento.isBefore(carrinho.getBloqueioAte())) {
            return retirarCarrinho(carrinho, pedido, momento,
                    "O prazo de reserva de " + prazoTexto() + " expirou. Adicione os itens novamente ao carrinho.", ator, true);
        }

        // Intervenção: pedido legado não recebe um bloqueio retroativo; sua disponibilidade será conferida antes da validação.
        if (pedido != null && carrinho.getBloqueioAte() == null) {
            if (ativos.stream().noneMatch(ItemCarrinho::isReservaAtiva)) return false;
            // Intervenção: flags de reserva sem timestamp são inconsistência, não autorização para aprovar compra nova sem limite.
            return retirarCarrinho(carrinho, pedido, momento,
                    "O prazo da reserva do pedido exige conferência. Adicione os itens em uma nova compra.", ator, false);
        }
        if (carrinho.getBloqueioAte() == null) {
            String antes = resumo(carrinho);
            renovarDatas(carrinho, momento);
            registrar(ator, "INICIAR_PRAZO_RESERVA_LEGADA", carrinho.getId(), antes, resumo(carrinho));
            alterou = true;
        }

        // Intervenção RN0032: entrada física concorrente é observada depois do lock; a ordem por livro complementa o mutex global.
        Map<Long, Livro> bloqueados = new TreeMap<>();
        for (Long livroId : ativos.stream().map(i -> i.getLivro().getId()).distinct().sorted().toList()) {
            Livro livro = livros.bloquear(livroId).orElseThrow(() -> new IllegalArgumentException("Livro do carrinho não encontrado."));
            em.refresh(livro, LockModeType.PESSIMISTIC_WRITE);
            bloqueados.put(livroId, livro);
        }
        Map<Long, Integer> legadosAlocados = new HashMap<>();
        for (ItemCarrinho item : ativos.stream().sorted(Comparator.comparing(ItemCarrinho::getId,
                Comparator.nullsLast(Comparator.naturalOrder()))).toList()) {
            Livro livro = bloqueados.get(item.getLivro().getId());
            long ocupadosAntes;
            if (item.isReservaAtiva() && item.getId() != null) {
                // Intervenção: se o físico foi reduzido fora do fluxo normal, mantém a prioridade verificável das reservas anteriores.
                ocupadosAntes = itens.quantidadeReservadaAntes(livro.getId(), item.getId(), momento);
            } else {
                // Intervenção: recuperar linha antiga não pode retirar exemplares de quem já tinha bloqueio válido.
                ocupadosAntes = itens.quantidadeReservada(livro.getId(), carrinho.getId(), momento)
                        + legadosAlocados.getOrDefault(livro.getId(), 0);
            }
            int limite = livro.isAtivo() ? (int) Math.max(0L, (long) livro.getEstoque() - ocupadosAntes) : 0;
            if (pedido != null && (item.getQuantidade() <= 0 || limite < item.getQuantidade() || !item.isReservaAtiva())) {
                // Intervenção: o pedido já finalizado mantém itens e valores históricos, sem aprovar uma compra com reserva incompleta.
                return retirarCarrinho(carrinho, pedido, momento,
                        "A reserva do pedido ficou indisponível após alteração de estoque. Adicione os itens em uma nova compra.", ator, false);
            }
            if (limite <= 0 || item.getQuantidade() <= 0) {
                retirarItem(carrinho, item, momento, "Produto indisponível após alteração de estoque (RN0032).", ator,
                        "RETIRAR_ITEM_INDISPONIVEL");
                avisar(carrinho, "Produto removido por indisponibilidade de estoque (RN0032). Confira os itens e a forma de pagamento.", ator,
                        "AVISAR_ALTERACAO_ESTOQUE");
                alterou = true;
            } else {
                if (item.getQuantidade() > limite) {
                    String antes = resumo(item);
                    item.setQuantidade(limite);
                    registrar(ator, "AJUSTAR_QUANTIDADE_RESERVADA", carrinho.getId(), antes, resumo(item));
                    avisar(carrinho, "Quantidade ajustada automaticamente ao estoque disponível (RN0032). Confira os itens e a forma de pagamento.", ator,
                            "AVISAR_ALTERACAO_ESTOQUE");
                    alterou = true;
                }
                if (!item.isReservaAtiva()) {
                    String antes = resumo(item);
                    item.setReservaAtiva(true);
                    registrar(ator, "RECUPERAR_RESERVA_LEGADA", carrinho.getId(), antes, resumo(item));
                    alterou = true;
                }
                legadosAlocados.merge(livro.getId(), item.getQuantidade(), Math::addExact);
            }
        }
        if (alterou && !carrinho.isFinalizado()) invalidarSelecao(carrinho, ator);
        if (carrinho.getItensAtivos().stream().anyMatch(ItemCarrinho::isReservaAtiva)
                && !momento.isBefore(carrinho.getBloqueioAte().minus(ANTECEDENCIA_AVISO))) {
            // Intervenção RN0044: o limite é inclusivo e a mensagem persistida não é duplicada nas próximas verificações.
            avisar(carrinho, "A reserva expira em cinco minutos ou menos, às " + carrinho.getBloqueioAte()
                    + ". Conclua a compra antes desse prazo.", ator, "AVISAR_EXPIRACAO_RESERVA");
        }
        return alterou;
    }

    public void confirmar(PedidoCompra pedido, boolean aprovada, String ator) {
        bloquear();
        CarrinhoCompra carrinho = carrinhos.bloquear(pedido.getCarrinhoId()).orElse(null);
        if (carrinho == null) return;
        // Intervenção RN0028: não revisa o físico após a baixa. Aprovar consome a reserva; reprovar retira todas as unidades da origem.
        for (ItemCarrinho item : carrinho.getItens()) {
            if (aprovada) {
                if (!item.isReservaAtiva()) continue;
                String antes = resumo(item); item.setReservaAtiva(false);
                registrar(ator, "CONSUMIR_RESERVA_APROVADA", carrinho.getId(), antes, resumo(item));
            } else if (!item.isRetirado() || item.isReservaAtiva()) {
                retirarItem(carrinho, item, agora(), "Compra reprovada: produto desbloqueado e mantido em estoque (RN0028).",
                        ator, "LIBERAR_RESERVA_REPROVACAO");
            }
        }
    }

    public void processarPendentes() {
        bloquear();
        // Intervenção: três consultas escalares delimitam o trabalho; históricos de compras definitivas não são carregados.
        LocalDateTime momento = agora();
        Set<String> candidatos = new TreeSet<>(carrinhos.candidatosRevisao(momento, momento.plus(ANTECEDENCIA_AVISO),
                "%A reserva expira em cinco minutos ou menos%"));
        List<Long> inconsistentes = itens.livrosComSaldoInconsistente(momento);
        if (!inconsistentes.isEmpty()) candidatos.addAll(itens.carrinhosComSaldoInconsistente(inconsistentes, momento));
        // Intervenção RN0044: também inclui compra ainda EM PROCESSAMENTO; nenhuma visita é necessária para liberar um prazo vencido.
        for (String id : candidatos)
            carrinhos.bloquear(id).ifPresent(c -> revisarBloqueado(c, "sistema-reservas"));
    }

    private boolean retirarCarrinho(CarrinhoCompra carrinho, PedidoCompra pedido, LocalDateTime momento,
                                     String motivo, String ator, boolean prazoEncerrado) {
        String antes = resumo(carrinho);
        for (ItemCarrinho item : carrinho.getItensAtivos())
            retirarItem(carrinho, item, momento, motivo, ator,
                    prazoEncerrado ? "EXPIRAR_ITEM_CARRINHO" : "LIBERAR_RESERVA_INDISPONIVEL");
        carrinho.setExpirado(true);
        avisar(carrinho, motivo, ator, prazoEncerrado ? "AVISAR_RESERVA_EXPIRADA" : "AVISAR_ALTERACAO_ESTOQUE");
        if (pedido != null) expirarPedido(pedido, motivo, ator);
        else invalidarSelecao(carrinho, ator);
        registrar(ator, prazoEncerrado ? "EXPIRAR_CARRINHO" : "LIBERAR_RESERVA_CARRINHO", carrinho.getId(), antes, resumo(carrinho));
        return true;
    }

    private void retirarItem(CarrinhoCompra carrinho, ItemCarrinho item, LocalDateTime momento,
                             String motivo, String ator, String operacao) {
        String antes = resumo(item);
        item.setReservaAtiva(false); item.setRetirado(true); item.setMotivoRetirada(motivo); item.setRetiradoEm(momento);
        // Intervenção RN0045/RNF0042: preserva a quantidade anterior na linha histórica e retira todas as unidades do produto.
        registrar(ator, operacao, carrinho.getId(), antes, resumo(item));
    }

    private void invalidarSelecao(CarrinhoCompra carrinho, String ator) {
        if (carrinho.getPagamentos().isEmpty() && carrinho.getCodigosCupons().isEmpty()) return;
        // Intervenção RN0032: a manutenção automática também impede reutilizar parcelas e cupons calculados para outro total.
        String antes = "pagamentos=" + carrinho.getPagamentos().size() + "; cupons=" + carrinho.getCodigosCupons();
        carrinho.getPagamentos().clear(); carrinho.getCodigosCupons().clear();
        registrar(ator, "REVISAR_PAGAMENTO_CARRINHO", carrinho.getId(), antes, "pagamentos=0; cupons=[]");
    }

    private void expirarPedido(PedidoCompra pedido, String motivo, String ator) {
        // Intervenção: o DRS não cria um status de cancelamento por tempo; conserva pedido, valores, itens e pagamentos registrados.
        String antes = "reservaExpirada=" + pedido.isReservaExpirada() + "; mensagem=" + pedido.getMensagemValidacao();
        pedido.setReservaExpirada(true);
        pedido.setMensagemValidacao(motivo + " O pedido permanece EM PROCESSAMENTO, sem baixa de estoque.");
        liberarCreditoPendente(pedido, ator);
        registrar(ator, "MARCAR_RESERVA_PEDIDO_EXPIRADA", pedido.getId().toString(), antes,
                "reservaExpirada=true; mensagem=" + pedido.getMensagemValidacao());
    }

    private void liberarCreditoPendente(PedidoCompra pedido, String ator) {
        Map<String, Cupom> relacionados = new TreeMap<>();
        for (UsoCupom uso : pedido.getCupons()) relacionados.put(uso.getCupom().getCodigo(), uso.getCupom());
        if (pedido.getCupomGerado() != null) relacionados.put(pedido.getCupomGerado().getCodigo(), pedido.getCupomGerado());
        Map<String, Cupom> bloqueados = new TreeMap<>();
        for (String codigo : relacionados.keySet()) cupons.bloquear(codigo).ifPresent(c -> bloqueados.put(codigo, c));
        Cupom diferenca = pedido.getCupomGerado() == null ? null : bloqueados.get(pedido.getCupomGerado().getCodigo());
        // Intervenção: crédito legado já convertido ou de origem divergente exige conferência e não pode ser devolvido novamente.
        boolean exigeConferencia = pedido.getCupomGerado() != null && (diferenca == null || diferenca.isUtilizado()
                || (diferenca.getPedidoOrigemId() != null && !pedido.getId().equals(diferenca.getPedidoOrigemId())));
        if (diferenca != null && (diferenca.getPedidoOrigemId() == null || pedido.getId().equals(diferenca.getPedidoOrigemId()))
                && diferenca.isLiberado()) {
            diferenca.setLiberado(false);
            registrar(ator, "BLOQUEAR_DIFERENCA_EXPIRACAO", diferenca.getCodigo(), "liberado=true", "liberado=false; pedido=" + pedido.getId());
        }
        if (exigeConferencia) {
            pedido.setMensagemValidacao(pedido.getMensagemValidacao() + " Os cupons exigem conferência antes de devolver crédito.");
            return;
        }
        for (UsoCupom uso : pedido.getCupons()) {
            Cupom cupom = bloqueados.get(uso.getCupom().getCodigo());
            if (cupom != null && "TROCA".equals(cupom.getTipo()) && pedido.getId().equals(cupom.getPedidoUtilizacaoId())) {
                String antes = "utilizado=" + cupom.isUtilizado() + "; pedido=" + cupom.getPedidoUtilizacaoId();
                cupom.setUtilizado(false); cupom.setPedidoUtilizacaoId(null);
                registrar(ator, "LIBERAR_CUPOM_EXPIRACAO", cupom.getCodigo(), antes, "utilizado=false; pedido=nenhum");
            }
        }
    }

    private void avisar(CarrinhoCompra carrinho, String mensagem, String ator, String operacao) {
        String antes = carrinho.getAvisoReserva();
        if (antes != null && antes.contains(mensagem)) return;
        String depois = antes == null || antes.isBlank() ? mensagem : antes + " " + mensagem;
        // Intervenção: limita apenas o histórico de apresentação, preservando mensagens completas nos registros de operação.
        carrinho.setAvisoReserva(depois.length() > 4000 ? depois.substring(depois.length() - 4000) : depois);
        registrar(ator, operacao, carrinho.getId(), "aviso=" + antes, "aviso=" + mensagem);
    }

    private LocalDateTime agora() { return LocalDateTime.now(clock); }
    private String prazoTexto() { return prazo.getSeconds() % 60 == 0 ? prazo.toMinutes() + " minutos" : prazo.toString(); }
    private String resumo(CarrinhoCompra carrinho) {
        return "carrinho=" + carrinho.getId() + "; ultimaInclusaoEm=" + carrinho.getUltimaInclusaoEm()
                + "; bloqueioAte=" + carrinho.getBloqueioAte() + "; expirado=" + carrinho.isExpirado()
                + "; itensAtivos=" + carrinho.getItensAtivos().size();
    }
    private String resumo(ItemCarrinho item) {
        return "livro=" + item.getLivro().getId() + "; quantidade=" + item.getQuantidade() + "; reservaAtiva=" + item.isReservaAtiva()
                + "; retirado=" + item.isRetirado() + "; retiradoEm=" + item.getRetiradoEm() + "; motivo=" + item.getMotivoRetirada();
    }
    private void registrar(String ator, String operacao, String referencia, String antes, String depois) {
        // Intervenção RNF0012: a auditoria confirma ou reverte com a reserva e não registra senha, número de cartão ou CVV.
        LogOperacao log = new LogOperacao(); log.setDataHora(agora()); log.setUsuario(ator);
        log.setOperacao(operacao); log.setReferencia(referencia); log.setAntes(antes); log.setDepois(depois); logs.save(log);
    }
}
