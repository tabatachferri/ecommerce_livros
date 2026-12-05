package br.com.ecommercelivros.model;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
/** RN0025/RNF0013: domínio persistido, preenchido por script de implantação. */
@Entity
public class BandeiraCartao {
    @Id
    private String nome;
    // Intervenção: acessores JavaBean para JPA e lista de bandeiras cadastradas.
    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }
}
