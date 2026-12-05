package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
/** Intervenção: RF0035/RN0023: cópia do endereço da compra preservada se o perfil for alterado. */
@Embeddable
public class EnderecoPedido {
    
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
    
    // Intervenção RN0023: preserva o limite de 500 caracteres aceito pelo formulário de endereço.
    @Column(length=500)
    private String observacoes;

    // Intervenção: acessores para persistência e apresentação dos dados reais.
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

}
