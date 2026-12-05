package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RNF0012: escritas de catálogo, estoque, carrinho e pedido com antes/depois e responsável. */
@Entity
public class LogOperacao {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private LocalDateTime dataHora;
    
    private String usuario;
    
    private String operacao;
    
    private String referencia;
    @Lob
    private String antes;
    @Lob
    private String depois;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public LocalDateTime getDataHora() { return dataHora; }
    public void setDataHora(LocalDateTime valor) { this.dataHora = valor; }
    public String getUsuario() { return usuario; }
    public void setUsuario(String valor) { this.usuario = valor; }
    public String getOperacao() { return operacao; }
    public void setOperacao(String valor) { this.operacao = valor; }
    public String getReferencia() { return referencia; }
    public void setReferencia(String valor) { this.referencia = valor; }
    public String getAntes() { return antes; }
    public void setAntes(String valor) { this.antes = valor; }
    public String getDepois() { return depois; }
    public void setDepois(String valor) { this.depois = valor; }

}
