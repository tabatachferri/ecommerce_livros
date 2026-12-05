package br.com.ecommercelivros.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

/** Intervenção RF0041–RF0045: cada solicitação registra as unidades de um item vendido sem alterar seu snapshot. */
@Entity
@Table(uniqueConstraints=@UniqueConstraint(name="uk_troca_chave_item", columnNames={"chave_solicitacao", "item_pedido_id"}),
        indexes={@Index(name="ix_troca_compra", columnList="pedido_compra_id"), @Index(name="ix_troca_estado", columnList="status")})
public class PedidoTroca {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional=false)
    private PedidoCompra pedidoCompra;
    @ManyToOne(optional=false)
    private ItemPedido itemPedido;
    private int quantidade;
    @Column(nullable=false)
    private String status;
    private LocalDateTime solicitadoEm;
    private LocalDateTime autorizadoEm;
    private LocalDateTime recebidoEm;
    private Boolean retornarEstoque;
    // Intervenção RF0045/RF0054: os vínculos únicos comprovam uma única emissão e uma única reentrada por recebimento.
    @OneToOne @JoinColumn(unique=true)
    private Cupom cupom;
    @OneToOne @JoinColumn(unique=true)
    private EntradaEstoque entradaEstoque;
    @Column(nullable=false, length=36)
    private String chaveSolicitacao;

    // Intervenção: o crédito utiliza o preço histórico do item e as unidades recebidas, sem frete ou preço atual do catálogo.
    public BigDecimal getValorCredito() { return itemPedido.getPrecoUnitario().multiply(BigDecimal.valueOf(quantidade)); }
    public Long getId() { return id; }
    public void setId(Long valor) { id = valor; }
    public PedidoCompra getPedidoCompra() { return pedidoCompra; }
    public void setPedidoCompra(PedidoCompra valor) { pedidoCompra = valor; }
    public ItemPedido getItemPedido() { return itemPedido; }
    public void setItemPedido(ItemPedido valor) { itemPedido = valor; }
    public int getQuantidade() { return quantidade; }
    public void setQuantidade(int valor) { quantidade = valor; }
    public String getStatus() { return status; }
    public void setStatus(String valor) { status = valor; }
    public LocalDateTime getSolicitadoEm() { return solicitadoEm; }
    public void setSolicitadoEm(LocalDateTime valor) { solicitadoEm = valor; }
    public LocalDateTime getAutorizadoEm() { return autorizadoEm; }
    public void setAutorizadoEm(LocalDateTime valor) { autorizadoEm = valor; }
    public LocalDateTime getRecebidoEm() { return recebidoEm; }
    public void setRecebidoEm(LocalDateTime valor) { recebidoEm = valor; }
    public Boolean getRetornarEstoque() { return retornarEstoque; }
    public void setRetornarEstoque(Boolean valor) { retornarEstoque = valor; }
    public Cupom getCupom() { return cupom; }
    public void setCupom(Cupom valor) { cupom = valor; }
    public EntradaEstoque getEntradaEstoque() { return entradaEstoque; }
    public void setEntradaEstoque(EntradaEstoque valor) { entradaEstoque = valor; }
    public String getChaveSolicitacao() { return chaveSolicitacao; }
    public void setChaveSolicitacao(String valor) { chaveSolicitacao = valor; }
}
