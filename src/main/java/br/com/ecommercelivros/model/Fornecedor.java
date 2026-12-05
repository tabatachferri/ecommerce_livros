package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RN0050: fornecedor previamente registrado para a entrada em estoque. */
@Entity
public class Fornecedor {
    @Id
    private String nome;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public String getNome() { return nome; }
    public void setNome(String valor) { this.nome = valor; }

}
