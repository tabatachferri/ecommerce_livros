package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

/** Intervenção RN0037/RN0038/RN0028/RF0053: validação posterior e baixa atômica.
 * Estoque insuficiente ou ausência de retorno não são tratados como recusa da operadora. */
@Service
@Transactional
public class PagamentoService {
    private final PedidoCompraRepository pedidos;
    private final LivroRepository livros;
    private final CupomRepository cupons;
    private final TransacaoClienteRepository transacoes;
    private final LogOperacaoRepository logs;
    private final OperadoraCartao operadora;
    private final UsoCupomRepository usos;
    // Intervenção RN0044/RN0028: a decisão financeira preserva, consome ou libera a reserva da mesma compra.
    private final ReservaCarrinhoService reservas;
    private final CarrinhoCompraRepository carrinhos;
    // Intervenção RN0028/RF0053: a baixa usa o saldo atual do banco, mesmo em pedidos anteriores às reservas.
    private final EntityManager em;

    public PagamentoService(PedidoCompraRepository pedidos, LivroRepository livros, CupomRepository cupons,
                            TransacaoClienteRepository transacoes, LogOperacaoRepository logs, OperadoraCartao operadora,
                            UsoCupomRepository usos, ReservaCarrinhoService reservas, CarrinhoCompraRepository carrinhos,
                            EntityManager em) {
        this.pedidos=pedidos; this.livros=livros; this.cupons=cupons;
        this.transacoes=transacoes; this.logs=logs; this.operadora=operadora; this.usos=usos;
        this.reservas=reservas; this.carrinhos=carrinhos; this.em=em;
    }

    @Transactional(readOnly=true)
    public List<PedidoCompra> pedidos() { return pedidos.findAll(Sort.by(Sort.Direction.DESC,"id")); }
    @Transactional(readOnly=true)
    public PedidoCompra pedido(Long id) { return pedidos.findById(id).orElseThrow(()->new IllegalArgumentException("Pedido não encontrado.")); }
    public boolean simulacao() { return operadora.simulacao(); }

    public PedidoCompra validar(Long id, String ator) {
        // Intervenção: mesma ordem de exclusão usada na inclusão/expiração; evita disputa entre liberação e aprovação.
        reservas.bloquear();
        PedidoCompra p=pedidos.bloquear(id).orElseThrow(()->new IllegalArgumentException("Pedido não encontrado."));
        // Intervenção RF0039/RF0040: consultar pagamento após despacho/entrega preserva o avanço e nunca repete a baixa.
        // Intervenção RF0041–RF0045: consultar uma compra em troca não repete a aprovação, a baixa ou o uso de cupons.
        if (List.of("APROVADA", "REPROVADA", "EM TRANSPORTE", "ENTREGUE", "EM TROCA", "TROCA AUTORIZADA", "TROCADO").contains(p.getStatus())) return p;
        exigir("EM PROCESSAMENTO".equals(p.getStatus()),"Este pedido não está aguardando validação do pagamento.");
        exigir(!p.isEstoqueBaixado(),"A baixa deste pedido já foi registrada; confira o histórico.");
        CarrinhoCompra carrinhoOrigem=carrinhos.bloquear(p.getCarrinhoId()).orElseThrow(()->new IllegalArgumentException("Carrinho do pedido não encontrado."));
        reservas.revisar(carrinhoOrigem,ator);
        // Intervenção RNF0042: não aprova uma compra após a liberação por prazo/indisponibilidade; não inventa novo status.
        if(p.isReservaExpirada()) return p;
        Map<Long,Cupom> selecionados=bloquearCupons(p);
        conferirVinculosAnteriores(p,selecionados,ator);
        String invalido=validarCupons(p,selecionados);
        if (invalido!=null) return concluir(p,false,invalido,"Validação dos cupons",selecionados,Map.of(),ator);

        // Intervenção RF0053: bloqueia e confere TODOS os livros antes de qualquer débito de estoque.
        Map<Long,Integer> quantidades=new TreeMap<>();
        for (ItemPedido item:p.getItens()) {
            exigir(item.getQuantidade()>0,"Quantidade inválida no pedido.");
            quantidades.merge(item.getLivroId(),item.getQuantidade(),Math::addExact);
        }
        exigir(!quantidades.isEmpty(),"Pedido não possui itens.");
        Map<Long,Livro> bloqueados=new LinkedHashMap<>();
        for (var item:quantidades.entrySet()) {
            Livro livro=livros.bloquear(item.getKey()).orElseThrow(()->new IllegalArgumentException("Livro do pedido não encontrado."));
            // Intervenção RN0028: refresh após o lock evita sobrescrever uma entrada de estoque concorrente com saldo antigo.
            em.refresh(livro,LockModeType.PESSIMISTIC_WRITE);
            exigir(reservas.disponivel(livro,p.getCarrinhoId())>=item.getValue(),"Estoque insuficiente para validar o pedido, considerando outras reservas. Nenhuma baixa foi realizada.");
            bloqueados.put(item.getKey(),livro);
        }

        // Intervenção RN0037: cada cartão tem retorno próprio; indisponibilidade preserva o estado pendente.
        boolean recusada=false, indisponivel=false, cartaoNaoMapeado=false;
        for (PagamentoPedido pagamento:p.getPagamentos()) {
            OperadoraCartao.Retorno retorno=operadora.validarAceite(pagamento,p.getId()+"-"+pagamento.getId());
            exigir(retorno!=null && retorno.situacao()!=null,"Operadora não apresentou um retorno válido.");
            String antes="resultado="+pagamento.getResultadoOperadora()+"; referencia="+pagamento.getReferenciaOperadora();
            pagamento.setResultadoOperadora(retorno.situacao().name());
            // Intervenção: referências são limitadas ao identificador técnico, sem mensagens/payload sensível.
            pagamento.setReferenciaOperadora(retorno.referencia());
            log(ator,"RETORNO_OPERADORA",pagamento.getId().toString(),antes,
                "pedido="+p.getId()+"; resultado="+retorno.situacao()+"; referencia="+retorno.referencia()+"; origem="+operadora.origem());
            recusada |= retorno.situacao()==OperadoraCartao.Situacao.RECUSADA;
            indisponivel |= retorno.situacao()==OperadoraCartao.Situacao.INDISPONIVEL;
            // Intervenção: distingue a configuração do teste de uma indisponibilidade simulada intencional.
            cartaoNaoMapeado |= operadora.simulacao() && retorno.referencia()!=null
                    && retorno.referencia().endsWith("-CARTAO_NAO_MAPEADO");
        }
        if (recusada) return concluir(p,false,"Pagamento recusado pela operadora. Estoque preservado.",operadora.origem(),selecionados,Map.of(),ator);
        if (indisponivel) {
            String antes=resumo(p);
            // Intervenção RN0037: explica o motivo acadêmico sem confundi-lo com ausência de integração real.
            String motivo = !operadora.simulacao() ? "Operadora indisponível ou sem integração."
                    : cartaoNaoMapeado ? "Cartão não previsto na simulação. Consulte o guia de cartões de teste e inicie uma nova compra com um cartão indicado."
                    : "Operadora indisponível no cenário de teste selecionado.";
            p.setMensagemValidacao(motivo+" Pedido permanece EM PROCESSAMENTO, sem baixa de estoque.");
            p.setOrigemValidacao(operadora.origem());
            log(ator,"VALIDAR_PAGAMENTO",p.getId().toString(),antes,resumo(p));
            return p;
        }
        // Intervenção RN0044: o prazo também pode vencer enquanto se aguarda a operadora; retorno tardio não autoriza a baixa.
        reservas.revisar(carrinhoOrigem,ator);
        if(p.isReservaExpirada()) return p;
        String origem=p.getPagamentos().isEmpty()?"Validação dos cupons":operadora.origem();
        return concluir(p,true,"Todas as formas de pagamento foram validadas. Baixa de estoque registrada.",origem,selecionados,bloqueados,ator);
    }

    private Map<Long,Cupom> bloquearCupons(PedidoCompra p) {
        // Intervenção: ordem estável é compartilhada com a finalização para serializar o uso de créditos.
        Map<Long,Cupom> mapa=new LinkedHashMap<>();
        for (UsoCupom uso:p.getCupons().stream().sorted(Comparator.comparing(u->u.getCupom().getCodigo())).toList()) {
            Cupom cupom=cupons.bloquear(uso.getCupom().getCodigo()).orElseThrow(()->new IllegalArgumentException("Cupom do pedido não encontrado."));
            mapa.put(cupom.getId(),cupom);
        }
        return mapa;
    }

    private String validarCupons(PedidoCompra p, Map<Long,Cupom> mapa) {
        // Intervenção RN0037: veracidade é conferida contra a base e o valor registrado; o DRS não fixa vencimento.
        BigDecimal soma=BigDecimal.ZERO;
        Set<Long> ids=new HashSet<>(); int promocionais=0;
        for (UsoCupom uso:p.getCupons()) {
            Cupom cupom=mapa.get(uso.getCupom().getId());
            if (cupom==null || !ids.add(cupom.getId()) || !cupom.isLiberado()
                || !("TROCA".equals(cupom.getTipo()) || "PROMOCIONAL".equals(cupom.getTipo()))
                || cupom.getValor()==null || cupom.getValor().signum()<=0 || uso.getValor()==null
                || cupom.getValor().compareTo(uso.getValor())!=0
                || (cupom.getCliente()!=null && !cupom.getCliente().getId().equals(p.getCliente().getId())))
                return "Cupom inválido na validação posterior (RN0037). Estoque preservado.";
            if ("TROCA".equals(cupom.getTipo()) && (!cupom.isUtilizado() || !p.getId().equals(cupom.getPedidoUtilizacaoId())))
                return "Cupom de troca não está reservado para este pedido (RN0037). Estoque preservado.";
            if ("PROMOCIONAL".equals(cupom.getTipo())) {
                if (cupom.isUtilizado()) return "Cupom promocional indisponível (RN0037). Estoque preservado.";
                promocionais++;
            }
            soma=soma.add(uso.getValor());
        }
        if (promocionais>1 || soma.compareTo(p.getValorCupons())!=0)
            return "Composição de cupons inválida (RN0037). Estoque preservado.";
        BigDecimal restante=p.getTotal().subtract(soma).max(BigDecimal.ZERO);
        BigDecimal pago=BigDecimal.ZERO;
        for (PagamentoPedido pagamento:p.getPagamentos()) {
            if (pagamento.getValor()==null || pagamento.getValor().signum()<=0
                || (soma.signum()==0 && pagamento.getValor().compareTo(new BigDecimal("10.00"))<0))
                return "Composição de cartões inválida. Estoque preservado.";
            pago=pago.add(pagamento.getValor());
        }
        if (pago.compareTo(restante)!=0 || (restante.signum()==0 && !p.getPagamentos().isEmpty()))
            return "Pagamento não corresponde ao total do pedido. Estoque preservado.";
        return null;
    }

    private void conferirVinculosAnteriores(PedidoCompra p, Map<Long,Cupom> selecionados, String ator) {
        // Intervenção: pedidos antigos não tinham o vínculo explícito; recupera somente quando a base comprova uso único.
        for (Cupom cupom:selecionados.values()) {
            if ("TROCA".equals(cupom.getTipo()) && cupom.isUtilizado() && cupom.getPedidoUtilizacaoId()==null) {
                List<Long> proprietarios=usos.pedidosNaoReprovados(cupom.getId());
                exigir(proprietarios.size()==1 && p.getId().equals(proprietarios.getFirst()),
                    "Uso de cupom antigo exige conferência: há vínculo ausente ou ambíguo. Pedido permanece em processamento.");
                cupom.setPedidoUtilizacaoId(p.getId());
                log(ator,"VINCULAR_CUPOM_ANTERIOR",cupom.getCodigo(),"pedido=nenhum","pedido="+p.getId());
            }
        }
        if (p.getCupomGerado()!=null) {
            // Intervenção: a guarda antecede até a reprovação por cupom inválido, evitando devolver crédito já convertido/gasto.
            Cupom diferenca=cupons.bloquear(p.getCupomGerado().getCodigo()).orElseThrow();
            exigir(!diferenca.isUtilizado(),"Cupom de diferença deste pedido já foi usado e exige conferência. Nenhum crédito foi devolvido.");
            exigir(diferenca.getPedidoOrigemId()==null || p.getId().equals(diferenca.getPedidoOrigemId()),
                "Origem do cupom de diferença divergente; confira os registros antes de validar.");
            if (diferenca.getPedidoOrigemId()==null || diferenca.isLiberado()) {
                String antes="origem="+diferenca.getPedidoOrigemId()+"; liberado="+diferenca.isLiberado();
                diferenca.setPedidoOrigemId(p.getId()); diferenca.setLiberado(false);
                log(ator,"VINCULAR_DIFERENCA_ANTERIOR",diferenca.getCodigo(),antes,"origem="+p.getId()+"; liberado=false");
            }
        }
    }

    private PedidoCompra concluir(PedidoCompra p, boolean aprovada, String mensagem, String origem,
                                   Map<Long,Cupom> selecionados, Map<Long,Livro> estoque, String ator) {
        String antes=resumo(p);
        if (aprovada) {
            Map<Long,Integer> quantidades=new TreeMap<>();
            for (ItemPedido i:p.getItens()) quantidades.merge(i.getLivroId(),i.getQuantidade(),Math::addExact);
            for (var item:quantidades.entrySet()) {
                Livro livro=estoque.get(item.getKey()); int saldo=livro.getEstoque();
                livro.setEstoque(saldo-item.getValue());
                log(ator,"BAIXAR_ESTOQUE",livro.getId().toString(),"estoque="+saldo,
                    "pedido="+p.getId()+"; livro="+livro.getId()+"; quantidade="+item.getValue()+"; estoque="+livro.getEstoque());
            }
            p.setEstoqueBaixado(true);
        } else {
            // Intervenção RN0028: devolve apenas reservas deste pedido; não libera cupom gasto por outra compra.
            for (Cupom cupom:selecionados.values()) if (p.getId().equals(cupom.getPedidoUtilizacaoId())) {
                cupom.setUtilizado(false); cupom.setPedidoUtilizacaoId(null);
                log(ator,"LIBERAR_CUPOM_REPROVACAO",cupom.getCodigo(),"utilizado=true; pedido="+p.getId(),"utilizado=false; pedido=nenhum");
            }
        }
        if (p.getCupomGerado()!=null) {
            Cupom diferenca=cupons.bloquear(p.getCupomGerado().getCodigo()).orElseThrow();
            // Intervenção: nunca permite somar a diferença de uma compra reprovada ao crédito devolvido.
            boolean anterior=diferenca.isLiberado(); diferenca.setLiberado(aprovada);
            log(ator,"LIBERAR_CUPOM_DIFERENCA",diferenca.getCodigo(),"liberado="+anterior,"liberado="+aprovada+"; pedido="+p.getId());
        }
        p.setStatus(aprovada?"APROVADA":"REPROVADA"); p.setValidadoEm(LocalDateTime.now());
        // Intervenção RN0028/RN0044: a baixa física já realizada é única; reserva é consumida/liberada sem outro débito.
        reservas.confirmar(p,aprovada,ator);
        p.setOrigemValidacao(origem); p.setMensagemValidacao(mensagem);
        atualizarHistorico(p,ator);
        log(ator,"VALIDAR_PAGAMENTO",p.getId().toString(),antes,resumo(p));
        return p;
    }

    private void atualizarHistorico(PedidoCompra p, String ator) {
        // Intervenção: associa também transações antigas identificadas exatamente pelo número do pedido.
        TransacaoCliente t=transacoes.findByPedidoId(p.getId()).orElseGet(()->
            transacoes.findByClienteIdOrderByDataHoraDesc(p.getCliente().getId()).stream()
                .filter(x->x.getPedido()==null && ("Pedido #"+p.getId()).equals(x.getDescricao())).findFirst()
                .orElseGet(()->{ TransacaoCliente novo=new TransacaoCliente(); novo.setCliente(p.getCliente());
                    novo.setDataHora(p.getDataHora()); novo.setValor(p.getTotal()); novo.setDescricao("Pedido #"+p.getId()); return novo; }));
        String antes=t.getStatus(); t.setPedido(p); t.setStatus(p.getStatus()); transacoes.save(t);
        log(ator,"ATUALIZAR_TRANSACAO_CLIENTE",p.getId().toString(),"status="+antes,"cliente="+p.getCliente().getId()+"; status="+p.getStatus());
    }
    private String resumo(PedidoCompra p) {
        return "pedido="+p.getId()+"; status="+p.getStatus()+"; estoqueBaixado="+p.isEstoqueBaixado()
            +"; validadoEm="+p.getValidadoEm()+"; origem="+p.getOrigemValidacao()+"; resultado="+p.getMensagemValidacao();
    }
    // Intervenção RNF0012: auditoria participa da transação e registra apenas dados de negócio não sensíveis.
    private void log(String ator, String operacao, String referencia, String antes, String depois) {
        LogOperacao log=new LogOperacao(); log.setUsuario(ator); log.setOperacao(operacao); log.setReferencia(referencia);
        log.setDataHora(LocalDateTime.now()); log.setAntes(antes); log.setDepois(depois); logs.save(log);
    }
    private void exigir(boolean condicao, String mensagem) { if (!condicao) throw new IllegalArgumentException(mensagem); }
}
