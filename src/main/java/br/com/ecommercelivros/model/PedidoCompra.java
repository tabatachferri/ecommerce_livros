package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0038 mantém os dados da compra; RN0037/RN0038 registram sua validação posterior. */
@Entity
// Intervenção RF0055/RNF0011: filtra por estado e intervalo antes de agregar os itens.
@Table(indexes=@Index(name="idx_pedido_status_data",columnList="status,data_hora"))
public class PedidoCompra {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(unique=true, nullable=false)
    private String carrinhoId;
    @ManyToOne(optional=false)
    private Cliente cliente;
    
    private LocalDateTime dataHora;
    
    private String status;
    // Intervenção RN0028/RF0053: registra a baixa única e a conclusão da validação, sem alterar valores históricos.
    @Column(columnDefinition="boolean default false")
    private boolean estoqueBaixado;
    // Intervenção RN0044: uma reserva vencida impede aprovação tardia sem criar um status inexistente no DRS.
    @Column(columnDefinition="boolean default false")
    private boolean reservaExpirada;
    private LocalDateTime validadoEm;
    private String origemValidacao;
    @Column(length=600)
    private String mensagemValidacao;
    // Intervenção RF0039/RF0040: datas técnicas registradas pelo servidor, sem novos campos obrigatórios no DRS.
    private LocalDateTime despachadoEm;
    private LocalDateTime entregueEm;
    @Embedded
    private EnderecoPedido endereco;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal subtotal;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal frete;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal total;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal valorCupons;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal creditoGerado;
    @OneToMany(mappedBy="pedido", cascade=CascadeType.ALL)
    private List<ItemPedido> itens = new ArrayList<>();
    @OneToMany(mappedBy="pedido")
    private List<PagamentoPedido> pagamentos = new ArrayList<>();
    @OneToMany(mappedBy="pedido", cascade=CascadeType.ALL)
    private List<UsoCupom> cupons = new ArrayList<>();
    @OneToOne
    private Cupom cupomGerado;

    // Intervenção: o histórico recebe o mesmo resultado do pedido para não manter compras aprovadas em processamento.
    public boolean isEstoqueBaixado() { return estoqueBaixado; }
    public void setEstoqueBaixado(boolean valor) { estoqueBaixado = valor; }
    public boolean isReservaExpirada() { return reservaExpirada; }
    public void setReservaExpirada(boolean valor) { reservaExpirada = valor; }
    public LocalDateTime getValidadoEm() { return validadoEm; }
    public void setValidadoEm(LocalDateTime valor) { validadoEm = valor; }
    public String getOrigemValidacao() { return origemValidacao; }
    public void setOrigemValidacao(String valor) { origemValidacao = valor; }
    public String getMensagemValidacao() { return mensagemValidacao; }
    public void setMensagemValidacao(String valor) { mensagemValidacao = valor; }
    // Intervenção: permite apresentar os mesmos marcos persistidos ao administrador e ao cliente.
    public LocalDateTime getDespachadoEm() { return despachadoEm; }
    public void setDespachadoEm(LocalDateTime valor) { despachadoEm = valor; }
    public LocalDateTime getEntregueEm() { return entregueEm; }
    public void setEntregueEm(LocalDateTime valor) { entregueEm = valor; }

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public String getCarrinhoId() { return carrinhoId; }
    public void setCarrinhoId(String valor) { this.carrinhoId = valor; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente valor) { this.cliente = valor; }
    public LocalDateTime getDataHora() { return dataHora; }
    public void setDataHora(LocalDateTime valor) { this.dataHora = valor; }
    public String getStatus() { return status; }
    public void setStatus(String valor) { this.status = valor; }
    public EnderecoPedido getEndereco() { return endereco; }
    public void setEndereco(EnderecoPedido valor) { this.endereco = valor; }
    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal valor) { this.subtotal = valor; }
    public BigDecimal getFrete() { return frete; }
    public void setFrete(BigDecimal valor) { this.frete = valor; }
    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal valor) { this.total = valor; }
    public BigDecimal getValorCupons() { return valorCupons; }
    public void setValorCupons(BigDecimal valor) { this.valorCupons = valor; }
    public BigDecimal getCreditoGerado() { return creditoGerado; }
    public void setCreditoGerado(BigDecimal valor) { this.creditoGerado = valor; }
    public List<ItemPedido> getItens() { return itens; }
    public void setItens(List<ItemPedido> valor) { this.itens = valor; }
    public List<PagamentoPedido> getPagamentos() { return pagamentos; }
    public void setPagamentos(List<PagamentoPedido> valor) { this.pagamentos = valor; }
    public List<UsoCupom> getCupons() { return cupons; }
    public void setCupons(List<UsoCupom> valor) { this.cupons = valor; }
    public Cupom getCupomGerado() { return cupomGerado; }
    public void setCupomGerado(Cupom valor) { this.cupomGerado = valor; }

}
