package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
/** RF0025: base persistente para histórico real; o módulo de vendas deverá registrar suas transações aqui. */
@Entity
public class TransacaoCliente {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false)
    private Cliente cliente;
    
    private java.time.LocalDateTime dataHora;
    @Column(precision = 19, scale = 2)
    private java.math.BigDecimal valor;
    
    private String status;
    
    private String descricao;
    // Intervenção RN0038: vínculo explícito permite atualizar a transação exata após validar o pedido.
    @OneToOne
    @JoinColumn(unique=true)
    private PedidoCompra pedido;
    public PedidoCompra getPedido() { return pedido; }
    public void setPedido(PedidoCompra valor) { pedido = valor; }

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente valor) { this.cliente = valor; }
    public java.time.LocalDateTime getDataHora() { return dataHora; }
    public void setDataHora(java.time.LocalDateTime valor) { this.dataHora = valor; }
    public java.math.BigDecimal getValor() { return valor; }
    public void setValor(java.math.BigDecimal valor) { this.valor = valor; }
    public String getStatus() { return status; }
    public void setStatus(String valor) { this.status = valor; }
    public String getDescricao() { return descricao; }
    public void setDescricao(String valor) { this.descricao = valor; }

}
