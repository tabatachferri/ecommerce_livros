package br.com.ecommercelivros.form;
import jakarta.validation.constraints.*;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0011/RN0011: dados obrigatórios do livro validados no servidor. */

public class LivroForm {
    @NotBlank @Size(max=150)
    private String titulo;
    @NotBlank @Size(max=150)
    private String autor;
    @NotBlank @Size(max=150)
    private String categorias;
    @NotBlank @Size(max=150)
    private String editora;
    @NotBlank @Size(max=150)
    private String edicao;
    @NotBlank @Size(max=150)
    private String isbn;
    @NotBlank @Size(max=150)
    private String codigoBarras;
    @NotBlank @Size(max=150)
    private String grupo;
    @Min(1)
    private int ano;
    @Min(1)
    private int paginas;
    @NotBlank @Size(max=10000)
    private String sinopse;
    @NotNull @DecimalMin("0.001") @Digits(integer=6, fraction=3)
    private BigDecimal altura;
    @NotNull @DecimalMin("0.001") @Digits(integer=6, fraction=3)
    private BigDecimal largura;
    @NotNull @DecimalMin("0.001") @Digits(integer=6, fraction=3)
    private BigDecimal peso;
    @NotNull @DecimalMin("0.001") @Digits(integer=6, fraction=3)
    private BigDecimal profundidade;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public String getTitulo() { return titulo; }
    public void setTitulo(String valor) { this.titulo = valor; }
    public String getAutor() { return autor; }
    public void setAutor(String valor) { this.autor = valor; }
    public String getCategorias() { return categorias; }
    public void setCategorias(String valor) { this.categorias = valor; }
    public String getEditora() { return editora; }
    public void setEditora(String valor) { this.editora = valor; }
    public String getEdicao() { return edicao; }
    public void setEdicao(String valor) { this.edicao = valor; }
    public String getIsbn() { return isbn; }
    public void setIsbn(String valor) { this.isbn = valor; }
    public String getCodigoBarras() { return codigoBarras; }
    public void setCodigoBarras(String valor) { this.codigoBarras = valor; }
    public String getGrupo() { return grupo; }
    public void setGrupo(String valor) { this.grupo = valor; }
    public int getAno() { return ano; }
    public void setAno(int valor) { this.ano = valor; }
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

}
