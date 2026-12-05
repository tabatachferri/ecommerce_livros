package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RN0011: cadastro completo de livros e preço baseado no maior custo e na margem. */
@Entity
public class Livro {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable=false)
    private String titulo;
    
    private String autor;
    @ElementCollection
    private List<String> categorias = new ArrayList<>();
    
    private int ano;
    
    private String editora;
    
    private String edicao;
    @Column(unique=true, nullable=false)
    private String isbn;
    
    private int paginas;
    @Lob
    private String sinopse;
    
    private BigDecimal altura;
    
    private BigDecimal largura;
    
    private BigDecimal peso;
    
    private BigDecimal profundidade;
    
    private String codigoBarras;
    @ManyToOne(optional=false)
    private GrupoPrecificacao grupo;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal maiorCusto = BigDecimal.ZERO;
    
    private int estoque;
    
    private boolean ativo = true;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public String getTitulo() { return titulo; }
    public void setTitulo(String valor) { this.titulo = valor; }
    public String getAutor() { return autor; }
    public void setAutor(String valor) { this.autor = valor; }
    public List<String> getCategorias() { return categorias; }
    public void setCategorias(List<String> valor) { this.categorias = valor; }
    public int getAno() { return ano; }
    public void setAno(int valor) { this.ano = valor; }
    public String getEditora() { return editora; }
    public void setEditora(String valor) { this.editora = valor; }
    public String getEdicao() { return edicao; }
    public void setEdicao(String valor) { this.edicao = valor; }
    public String getIsbn() { return isbn; }
    public void setIsbn(String valor) { this.isbn = valor; }
    public int getPaginas() { return paginas; }
    public void setPaginas(int valor) { this.paginas = valor; }
    public String getSinopse() { return sinopse; }
    public void setSinopse(String valor) { this.sinopse = valor; }
    public BigDecimal getAltura() { return altura; }
    public void setAltura(BigDecimal valor) { this.altura = valor; }
    public BigDecimal getLargura() { return largura; }
    public void setLargura(BigDecimal valor) { this.largura = valor; }
    public BigDecimal getPeso() { return peso; }
    public void setPeso(BigDecimal valor) { this.peso = valor; }
    public BigDecimal getProfundidade() { return profundidade; }
    public void setProfundidade(BigDecimal valor) { this.profundidade = valor; }
    public String getCodigoBarras() { return codigoBarras; }
    public void setCodigoBarras(String valor) { this.codigoBarras = valor; }
    public GrupoPrecificacao getGrupo() { return grupo; }
    public void setGrupo(GrupoPrecificacao valor) { this.grupo = valor; }
    public BigDecimal getMaiorCusto() { return maiorCusto; }
    public void setMaiorCusto(BigDecimal valor) { this.maiorCusto = valor; }
    public int getEstoque() { return estoque; }
    public void setEstoque(int valor) { this.estoque = valor; }
    public boolean isAtivo() { return ativo; }
    public void setAtivo(boolean valor) { this.ativo = valor; }
    // RF0052/RN0051: todos os exemplares têm o preço calculado pelo maior custo recebido.
    public BigDecimal getPreco() { return maiorCusto.multiply(BigDecimal.ONE.add(grupo.getMargem().divide(new BigDecimal("100")))).setScale(2, java.math.RoundingMode.HALF_UP); }
}
