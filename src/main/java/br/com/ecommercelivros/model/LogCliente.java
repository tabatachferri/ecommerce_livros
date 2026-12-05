package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
/** RNF0012: histórico de escritas na mesma transação, com valores anteriores e posteriores sem credenciais. */
@Entity
public class LogCliente {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private java.time.LocalDateTime dataHora;
    
    private Long clienteId;
    
    private String usuario;
    
    private String operacao;
    @Lob
    private String antes;
    @Lob
    private String depois;

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public java.time.LocalDateTime getDataHora() { return dataHora; }
    public void setDataHora(java.time.LocalDateTime valor) { this.dataHora = valor; }
    public Long getClienteId() { return clienteId; }
    public void setClienteId(Long valor) { this.clienteId = valor; }
    public String getUsuario() { return usuario; }
    public void setUsuario(String valor) { this.usuario = valor; }
    public String getOperacao() { return operacao; }
    public void setOperacao(String valor) { this.operacao = valor; }
    public String getAntes() { return antes; }
    public void setAntes(String valor) { this.antes = valor; }
    public String getDepois() { return depois; }
    public void setDepois(String valor) { this.depois = valor; }

}
