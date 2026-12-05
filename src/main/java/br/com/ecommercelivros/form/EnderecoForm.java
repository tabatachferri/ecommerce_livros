package br.com.ecommercelivros.form;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
import org.springframework.format.annotation.DateTimeFormat;
/** Valida no servidor todos os componentes obrigatórios de endereço (RN0023). */

public class EnderecoForm {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    // Cadastro: identificação automática dispensa pedir um nome do endereço ao cliente.
    private String apelido = "Endereço";
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String tipoResidencia;
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String tipoLogradouro;
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String logradouro;
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String numero;
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String bairro;
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String cidade;
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String estado;
    @NotBlank(message = "Campo obrigatório (RN0023).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String pais;
    @NotBlank(message = "Informe o CEP.") @Pattern(regexp = "[0-9]{5}-?[0-9]{3}", message = "CEP deve conter 8 dígitos.")
    private String cep;
    @Size(max = 500, message = "Use até 500 caracteres.")
    private String observacoes = "";
    
    private boolean residencial = true;
    
    private boolean cobranca = true;
    
    private boolean entrega = true;

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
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
    public String getCidade() { return cidade; }
    public void setCidade(String valor) { this.cidade = valor; }
    public String getEstado() { return estado; }
    public void setEstado(String valor) { this.estado = valor; }
    public String getPais() { return pais; }
    public void setPais(String valor) { this.pais = valor; }
    public String getCep() { return cep; }
    public void setCep(String valor) { this.cep = valor; }
    public String getObservacoes() { return observacoes; }
    public void setObservacoes(String valor) { this.observacoes = valor; }
    public boolean isResidencial() { return residencial; }
    public void setResidencial(boolean valor) { this.residencial = valor; }
    public boolean isCobranca() { return cobranca; }
    public void setCobranca(boolean valor) { this.cobranca = valor; }
    public boolean isEntrega() { return entrega; }
    public void setEntrega(boolean valor) { this.entrega = valor; }

}
