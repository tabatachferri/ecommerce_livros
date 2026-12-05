package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0038: título, quantidade e preço ficam registrados sem depender de alterações do catálogo. */
@Entity
// Intervenção RNF0011: índice da associação usada na agregação mensal.
@Table(indexes=@Index(name="idx_item_pedido_historico",columnList="pedido_id"))
public class ItemPedido {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional=false)
    private PedidoCompra pedido;
    
    private Long livroId;
    
    private String titulo;
    // Intervenção RF0055: congela as categorias na venda para alterações futuras do catálogo não reescreverem o histórico.
    @ElementCollection
    @CollectionTable(name="item_pedido_categoria",joinColumns=@JoinColumn(name="item_pedido_id"),
        uniqueConstraints=@UniqueConstraint(columnNames={"item_pedido_id","categoria"}),
        indexes=@Index(name="idx_categoria_historico",columnList="categoria,item_pedido_id"))
    @Column(name="categoria",nullable=false)
    private Set<String> categorias = new LinkedHashSet<>();
    public Set<String> getCategorias() { return categorias; }
    public void setCategorias(Collection<String> valores) { categorias=new LinkedHashSet<>(valores); }

    
    private int quantidade;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal precoUnitario;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public PedidoCompra getPedido() { return pedido; }
    public void setPedido(PedidoCompra valor) { this.pedido = valor; }
    public Long getLivroId() { return livroId; }
    public void setLivroId(Long valor) { this.livroId = valor; }
    public String getTitulo() { return titulo; }
    public void setTitulo(String valor) { this.titulo = valor; }
    public int getQuantidade() { return quantidade; }
    public void setQuantidade(int valor) { this.quantidade = valor; }
    public BigDecimal getPrecoUnitario() { return precoUnitario; }
    public void setPrecoUnitario(BigDecimal valor) { this.precoUnitario = valor; }
    public BigDecimal getSubtotal() { return precoUnitario.multiply(BigDecimal.valueOf(quantidade)); }
}
