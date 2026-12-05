package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0051/RN0050: entrada rastreável; não existe baixa de estoque nesta entrega. */
@Entity
public class EntradaEstoque {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional=false)
    private Livro livro;
    
    private int quantidade;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal custo;
    @ManyToOne(optional=false)
    private Fornecedor fornecedor;
    
    private LocalDate dataEntrada;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public Livro getLivro() { return livro; }
    public void setLivro(Livro valor) { this.livro = valor; }
    public int getQuantidade() { return quantidade; }
    public void setQuantidade(int valor) { this.quantidade = valor; }
    public BigDecimal getCusto() { return custo; }
    public void setCusto(BigDecimal valor) { this.custo = valor; }
    public Fornecedor getFornecedor() { return fornecedor; }
    public void setFornecedor(Fornecedor valor) { this.fornecedor = valor; }
    public LocalDate getDataEntrada() { return dataEntrada; }
    public void setDataEntrada(LocalDate valor) { this.dataEntrada = valor; }

}
