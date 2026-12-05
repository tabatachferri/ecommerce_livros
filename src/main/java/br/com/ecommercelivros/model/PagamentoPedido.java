package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0036/RN0024: somente dados protegidos; CVV nunca é armazenado ou registrado no log. */
@Entity
public class PagamentoPedido {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional=false)
    private CarrinhoCompra carrinho;
    @ManyToOne
    private PedidoCompra pedido;
    
    private Long cartaoPerfilId;
    @Column(length=1024)
    private String numeroProtegido;
    
    private String ultimosDigitos;
    
    private String nomeImpresso;
    
    private String bandeira;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal valor;
    // Intervenção RN0037/RNF0012: somente resultado e referência técnica do aceite, sem PAN/CVV no log.
    private String resultadoOperadora;
    private String referenciaOperadora;
    public String getResultadoOperadora() { return resultadoOperadora; }
    public void setResultadoOperadora(String valor) { resultadoOperadora = valor; }
    public String getReferenciaOperadora() { return referenciaOperadora; }
    public void setReferenciaOperadora(String valor) { referenciaOperadora = valor; }

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public CarrinhoCompra getCarrinho() { return carrinho; }
    public void setCarrinho(CarrinhoCompra valor) { this.carrinho = valor; }
    public PedidoCompra getPedido() { return pedido; }
    public void setPedido(PedidoCompra valor) { this.pedido = valor; }
    public Long getCartaoPerfilId() { return cartaoPerfilId; }
    public void setCartaoPerfilId(Long valor) { this.cartaoPerfilId = valor; }
    public String getNumeroProtegido() { return numeroProtegido; }
    public void setNumeroProtegido(String valor) { this.numeroProtegido = valor; }
    public String getUltimosDigitos() { return ultimosDigitos; }
    public void setUltimosDigitos(String valor) { this.ultimosDigitos = valor; }
    public String getNomeImpresso() { return nomeImpresso; }
    public void setNomeImpresso(String valor) { this.nomeImpresso = valor; }
    public String getBandeira() { return bandeira; }
    public void setBandeira(String valor) { this.bandeira = valor; }
    public BigDecimal getValor() { return valor; }
    public void setValor(BigDecimal valor) { this.valor = valor; }

}
