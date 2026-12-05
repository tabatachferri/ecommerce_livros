package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0037/RN0036: cupom de valor integral; troca pertence a um cliente e é usada uma vez. */
@Entity
public class Cupom {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(unique=true, nullable=false)
    private String codigo;
    @Column(nullable=false)
    private String tipo;
    @ManyToOne
    private Cliente cliente;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal valor;
    
    private boolean utilizado;
    // Intervenção RN0037: identifica quem reservou o crédito; a diferença só pode ser usada depois da aprovação.
    private Long pedidoUtilizacaoId;
    private Long pedidoOrigemId;
    @Column(columnDefinition="boolean default true")
    private boolean liberado = true;

    public Long getPedidoUtilizacaoId() { return pedidoUtilizacaoId; }
    public void setPedidoUtilizacaoId(Long valor) { pedidoUtilizacaoId = valor; }
    public Long getPedidoOrigemId() { return pedidoOrigemId; }
    public void setPedidoOrigemId(Long valor) { pedidoOrigemId = valor; }
    public boolean isLiberado() { return liberado; }
    public void setLiberado(boolean valor) { liberado = valor; }

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public String getCodigo() { return codigo; }
    public void setCodigo(String valor) { this.codigo = valor; }
    public String getTipo() { return tipo; }
    public void setTipo(String valor) { this.tipo = valor; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente valor) { this.cliente = valor; }
    public BigDecimal getValor() { return valor; }
    public void setValor(BigDecimal valor) { this.valor = valor; }
    public boolean isUtilizado() { return utilizado; }
    public void setUtilizado(boolean valor) { this.utilizado = valor; }

}
