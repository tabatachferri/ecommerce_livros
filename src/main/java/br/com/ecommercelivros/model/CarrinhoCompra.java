package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0031/RF0032/RN0044: carrinho persistido com prazo de bloqueio relativo à última inclusão. */
@Entity
// Intervenção: o agendador seleciona pelos prazos, sem carregar todos os carrinhos e seus históricos a cada intervalo.
@Table(indexes=@Index(name="ix_carrinho_prazo", columnList="bloqueio_ate,finalizado"))
public class CarrinhoCompra {
    @ElementCollection
    private List<String> codigosCupons = new ArrayList<>();
    @Id
    private String id;
    @ManyToOne
    private Cliente cliente;
    @Embedded
    private EnderecoPedido endereco;
    
    private boolean finalizado;
    // Intervenção RN0044: o prazo é calculado no servidor; navegar ou alterar endereço não renova a reserva.
    private LocalDateTime ultimaInclusaoEm;
    private LocalDateTime bloqueioAte;
    @Column(length=4000)
    private String avisoReserva;
    @Column(columnDefinition="boolean default false")
    private boolean expirado;
    @OneToMany(mappedBy="carrinho", cascade=CascadeType.ALL, orphanRemoval=true)
    private List<ItemCarrinho> itens = new ArrayList<>();
    @OneToMany(mappedBy="carrinho", cascade=CascadeType.ALL, orphanRemoval=true)
    private List<PagamentoPedido> pagamentos = new ArrayList<>();

    // Intervenção RNF0042: a coleção completa conserva as retiradas e a coleção ativa determina os itens compráveis.
    public List<ItemCarrinho> getItensAtivos() { return itens.stream().filter(i -> !i.isRetirado()).toList(); }
    public boolean isCompraBloqueada() { return expirado || getItensAtivos().isEmpty(); }
    public LocalDateTime getUltimaInclusaoEm() { return ultimaInclusaoEm; }
    public void setUltimaInclusaoEm(LocalDateTime valor) { ultimaInclusaoEm = valor; }
    public LocalDateTime getBloqueioAte() { return bloqueioAte; }
    public void setBloqueioAte(LocalDateTime valor) { bloqueioAte = valor; }
    public String getAvisoReserva() { return avisoReserva; }
    public void setAvisoReserva(String valor) { avisoReserva = valor; }
    public boolean isExpirado() { return expirado; }
    public void setExpirado(boolean valor) { expirado = valor; }

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public List<String> getCodigosCupons() { return codigosCupons; }
    public void setCodigosCupons(List<String> valor) { this.codigosCupons = valor; }
    public String getId() { return id; }
    public void setId(String valor) { this.id = valor; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente valor) { this.cliente = valor; }
    public EnderecoPedido getEndereco() { return endereco; }
    public void setEndereco(EnderecoPedido valor) { this.endereco = valor; }
    public boolean isFinalizado() { return finalizado; }
    public void setFinalizado(boolean valor) { this.finalizado = valor; }
    public List<ItemCarrinho> getItens() { return itens; }
    public void setItens(List<ItemCarrinho> valor) { this.itens = valor; }
    public List<PagamentoPedido> getPagamentos() { return pagamentos; }
    public void setPagamentos(List<PagamentoPedido> valor) { this.pagamentos = valor; }

}
