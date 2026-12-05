package br.com.ecommercelivros.form;
import jakarta.validation.constraints.*;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0051/RN0050: a entrada exige livro, quantidade, custo, fornecedor e data. */

public class EntradaForm {
    @NotNull
    private Long livroId;
    @Min(1) @Max(1000000)
    private int quantidade;
    @NotNull @DecimalMin("0.01") @Digits(integer=8,fraction=2)
    private BigDecimal custo;
    @NotBlank @Size(max=150)
    private String fornecedor;
    @NotNull @PastOrPresent
    private LocalDate dataEntrada;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getLivroId() { return livroId; }
    public void setLivroId(Long valor) { this.livroId = valor; }
    public int getQuantidade() { return quantidade; }
    public void setQuantidade(int valor) { this.quantidade = valor; }
    public BigDecimal getCusto() { return custo; }
    public void setCusto(BigDecimal valor) { this.custo = valor; }
    public String getFornecedor() { return fornecedor; }
    public void setFornecedor(String valor) { this.fornecedor = valor; }
    public LocalDate getDataEntrada() { return dataEntrada; }
    public void setDataEntrada(LocalDate valor) { this.dataEntrada = valor; }

}
