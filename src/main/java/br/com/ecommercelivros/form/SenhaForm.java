package br.com.ecommercelivros.form;

/** RF0028: altera somente a senha, exigindo a senha atual e a confirmação da nova senha. */

public class SenhaForm {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    
    private String senhaAtual = "";
    
    private String senha = "";
    
    private String confirmacaoSenha = "";

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public String getSenhaAtual() { return senhaAtual; }
    public void setSenhaAtual(String valor) { this.senhaAtual = valor; }
    public String getSenha() { return senha; }
    public void setSenha(String valor) { this.senha = valor; }
    public String getConfirmacaoSenha() { return confirmacaoSenha; }
    public void setConfirmacaoSenha(String valor) { this.confirmacaoSenha = valor; }

}
