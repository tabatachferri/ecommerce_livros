package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RN0013/RF0052: margem parametrizada usada para calcular o preço de venda. */
@Entity
public class GrupoPrecificacao {
    @Id
    private String nome;
    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal margem;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public String getNome() { return nome; }
    public void setNome(String valor) { this.nome = valor; }
    public BigDecimal getMargem() { return margem; }
    public void setMargem(BigDecimal valor) { this.margem = valor; }

}
