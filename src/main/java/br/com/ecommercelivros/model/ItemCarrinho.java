package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0031/RN0031: quantidade validada nas inclusões e alterações. */
@Entity
// Intervenção: índices técnicos atendem ao saldo por produto e à revisão por carrinho sem varrer linhas históricas.
@Table(indexes={@Index(name="ix_item_reserva_livro", columnList="livro_id,reserva_ativa,retirado"),
        @Index(name="ix_item_reserva_carrinho", columnList="carrinho_id,retirado,reserva_ativa"),
        @Index(name="ix_item_reserva_ativa", columnList="reserva_ativa,retirado")})
public class ItemCarrinho {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional=false)
    private CarrinhoCompra carrinho;
    @ManyToOne(optional=false)
    private Livro livro;
    
    private int quantidade;
    // Intervenção RN0044/RN0045/RNF0042: preserva a linha retirada para explicar a expiração sem reservar ou cobrar o item.
    @Column(columnDefinition="boolean default false")
    private boolean reservaAtiva;
    @Column(columnDefinition="boolean default false")
    private boolean retirado;
    @Column(length=800)
    private String motivoRetirada;
    private LocalDateTime retiradoEm;

    // Intervenção: os estados são persistidos pelo serviço; quantidades retiradas continuam disponíveis para a mensagem histórica.
    public boolean isReservaAtiva() { return reservaAtiva; }
    public void setReservaAtiva(boolean valor) { reservaAtiva = valor; }
    public boolean isRetirado() { return retirado; }
    public void setRetirado(boolean valor) { retirado = valor; }
    public String getMotivoRetirada() { return motivoRetirada; }
    public void setMotivoRetirada(String valor) { motivoRetirada = valor; }
    public LocalDateTime getRetiradoEm() { return retiradoEm; }
    public void setRetiradoEm(LocalDateTime valor) { retiradoEm = valor; }

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public CarrinhoCompra getCarrinho() { return carrinho; }
    public void setCarrinho(CarrinhoCompra valor) { this.carrinho = valor; }
    public Livro getLivro() { return livro; }
    public void setLivro(Livro valor) { this.livro = valor; }
    public int getQuantidade() { return quantidade; }
    public void setQuantidade(int valor) { this.quantidade = valor; }
    // Intervenção RNF0042: a linha retirada permanece visível, mas deixa de compor qualquer total da compra.
    public BigDecimal getSubtotal() { return retirado ? BigDecimal.ZERO.setScale(2) : livro.getPreco().multiply(BigDecimal.valueOf(quantidade)); }
}
