package br.com.ecommercelivros.form;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
import org.springframework.format.annotation.DateTimeFormat;
/** Intervenção: DTO evita sobrescrever senha, status e relacionamentos na alteração. */

public class ClienteForm {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @NotBlank(message = "Campo obrigatório (RN0026).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String nome;
    @NotBlank(message = "Campo obrigatório (RN0026).") @Size(max = 150, message = "Use até 150 caracteres.")
    private String genero;
    // Cadastro: apenas o tipo do telefone é opcional; DDD e número continuam obrigatórios.
    @Size(max = 150, message = "Use até 150 caracteres.")
    private String tipoTelefone;
    @Pattern(regexp = "[1-9][0-9]", message = "DDD deve ter dois dígitos.") @NotBlank(message = "Informe o DDD.")
    private String ddd;
    @Pattern(regexp = "[0-9]{8,9}", message = "Telefone deve conter 8 ou 9 dígitos, sem DDD.") @NotBlank(message = "Informe o telefone.")
    private String telefone;
    @NotBlank(message = "Informe o CPF.") @Size(max = 14, message = "CPF inválido.")
    private String cpf;
    @NotBlank(message = "Informe o e-mail.") @Email(message = "E-mail inválido.") @Size(max = 150, message = "Use até 150 caracteres.")
    private String email;
    @NotNull(message = "Informe a data de nascimento.") @Past(message = "Data de nascimento deve estar no passado.") @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate dataNascimento;
    
    private String senha = "";
    
    private String confirmacaoSenha = "";
    // Intervenção: só cadastro recebe endereço; edição pessoal usa manutenção separada.
    @Valid
    private EnderecoForm endereco;

    // Cadastro: endereços adicionais só são validados quando a respectiva opção está marcada.
    private boolean usarOutraCobranca;
    private boolean usarOutraEntrega;
    private EnderecoForm enderecoCobranca;
    private EnderecoForm enderecoEntrega;
    public boolean isUsarOutraCobranca(){return usarOutraCobranca;}
    public void setUsarOutraCobranca(boolean v){usarOutraCobranca=v;}
    public boolean isUsarOutraEntrega(){return usarOutraEntrega;}
    public void setUsarOutraEntrega(boolean v){usarOutraEntrega=v;}
    public EnderecoForm getEnderecoCobranca(){return enderecoCobranca;}
    public void setEnderecoCobranca(EnderecoForm v){enderecoCobranca=v;}
    public EnderecoForm getEnderecoEntrega(){return enderecoEntrega;}
    public void setEnderecoEntrega(EnderecoForm v){enderecoEntrega=v;}

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public String getNome() { return nome; }
    public void setNome(String valor) { this.nome = valor; }
    public String getGenero() { return genero; }
    public void setGenero(String valor) { this.genero = valor; }
    public String getTipoTelefone() { return tipoTelefone; }
    public void setTipoTelefone(String valor) { this.tipoTelefone = valor; }
    public String getDdd() { return ddd; }
    public void setDdd(String valor) { this.ddd = valor; }
    public String getTelefone() { return telefone; }
    public void setTelefone(String valor) { this.telefone = valor; }
    public String getCpf() { return cpf; }
    public void setCpf(String valor) { this.cpf = valor; }
    public String getEmail() { return email; }
    public void setEmail(String valor) { this.email = valor; }
    public LocalDate getDataNascimento() { return dataNascimento; }
    public void setDataNascimento(LocalDate valor) { this.dataNascimento = valor; }
    public String getSenha() { return senha; }
    public void setSenha(String valor) { this.senha = valor; }
    public String getConfirmacaoSenha() { return confirmacaoSenha; }
    public void setConfirmacaoSenha(String valor) { this.confirmacaoSenha = valor; }
    public EnderecoForm getEndereco() { return endereco; }
    public void setEndereco(EnderecoForm valor) { this.endereco = valor; }

}
