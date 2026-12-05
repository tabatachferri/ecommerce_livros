package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
/** RF0027: número protegido; código de segurança validado no formulário e nunca persistido. */
@Entity
public class CartaoCliente {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "cliente_id")
    private Cliente cliente;
    @Column(nullable = false, length = 1024)
    private String numeroProtegido;
    
    private String ultimosDigitos;
    
    private String nomeImpresso;
    
    private String bandeira;
    
    private boolean preferencial;

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente valor) { this.cliente = valor; }
    public String getNumeroProtegido() { return numeroProtegido; }
    public void setNumeroProtegido(String valor) { this.numeroProtegido = valor; }
    public String getUltimosDigitos() { return ultimosDigitos; }
    public void setUltimosDigitos(String valor) { this.ultimosDigitos = valor; }
    public String getNomeImpresso() { return nomeImpresso; }
    public void setNomeImpresso(String valor) { this.nomeImpresso = valor; }
    public String getBandeira() { return bandeira; }
    public void setBandeira(String valor) { this.bandeira = valor; }
    public boolean isPreferencial() { return preferencial; }
    public void setPreferencial(boolean valor) { this.preferencial = valor; }

}
