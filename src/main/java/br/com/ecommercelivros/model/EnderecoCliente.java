package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
/** RF0026, RN0021–RN0023: um endereço pode servir como residencial, cobrança e entrega. */
@Entity
public class EnderecoCliente {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "cliente_id")
    private Cliente cliente;
    
    private String apelido;
    
    private String tipoResidencia;
    
    private String tipoLogradouro;
    
    private String logradouro;
    
    private String numero;
    
    private String bairro;
    
    private String cep;
    
    private String cidade;
    
    private String estado;
    
    private String pais;
    
    // Intervenção RN0023: o banco aceita o mesmo limite de observações definido no formulário.
    @Column(length=500)
    private String observacoes;
    
    private boolean residencial;
    
    private boolean cobranca;
    
    private boolean entrega;

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente valor) { this.cliente = valor; }
    public String getApelido() { return apelido; }
    public void setApelido(String valor) { this.apelido = valor; }
    public String getTipoResidencia() { return tipoResidencia; }
    public void setTipoResidencia(String valor) { this.tipoResidencia = valor; }
    public String getTipoLogradouro() { return tipoLogradouro; }
    public void setTipoLogradouro(String valor) { this.tipoLogradouro = valor; }
    public String getLogradouro() { return logradouro; }
    public void setLogradouro(String valor) { this.logradouro = valor; }
    public String getNumero() { return numero; }
    public void setNumero(String valor) { this.numero = valor; }
    public String getBairro() { return bairro; }
    public void setBairro(String valor) { this.bairro = valor; }
    public String getCep() { return cep; }
    public void setCep(String valor) { this.cep = valor; }
    public String getCidade() { return cidade; }
    public void setCidade(String valor) { this.cidade = valor; }
    public String getEstado() { return estado; }
    public void setEstado(String valor) { this.estado = valor; }
    public String getPais() { return pais; }
    public void setPais(String valor) { this.pais = valor; }
    public String getObservacoes() { return observacoes; }
    public void setObservacoes(String valor) { this.observacoes = valor; }
    public boolean isResidencial() { return residencial; }
    public void setResidencial(boolean valor) { this.residencial = valor; }
    public boolean isCobranca() { return cobranca; }
    public void setCobranca(boolean valor) { this.cobranca = valor; }
    public boolean isEntrega() { return entrega; }
    public void setEntrega(boolean valor) { this.entrega = valor; }

}
