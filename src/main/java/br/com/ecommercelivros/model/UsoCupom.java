package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RN0035: valor máximo do cupom registrado no pedido, sem descontos parciais escolhidos pelo usuário. */
@Entity
public class UsoCupom {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional=false)
    private PedidoCompra pedido;
    @ManyToOne(optional=false)
    private Cupom cupom;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal valor;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public PedidoCompra getPedido() { return pedido; }
    public void setPedido(PedidoCompra valor) { this.pedido = valor; }
    public Cupom getCupom() { return cupom; }
    public void setCupom(Cupom valor) { this.cupom = valor; }
    public BigDecimal getValor() { return valor; }
    public void setValor(BigDecimal valor) { this.valor = valor; }

}
