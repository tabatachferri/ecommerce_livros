package br.com.ecommercelivros.form;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
import org.springframework.format.annotation.DateTimeFormat;
/** RN0024–RN0025: valida cartão e CVV sem devolver esses valores à página. */

public class CartaoForm {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @NotBlank(message = "Informe o número do cartão.") @Pattern(regexp = "[0-9]{13,19}", message = "Cartão deve conter 13 a 19 dígitos.")
    private String numero;
    @NotBlank(message = "Informe o nome impresso.") @Size(max = 150)
    private String nomeImpresso;
    @NotBlank(message = "Selecione uma bandeira.")
    private String bandeira;
    @NotBlank(message = "Informe o código de segurança.") @Pattern(regexp = "[0-9]{3,4}", message = "Código de segurança deve ter 3 ou 4 dígitos.")
    private String codigoSeguranca;
    
    private boolean preferencial;

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public String getNumero() { return numero; }
    public void setNumero(String valor) { this.numero = valor; }
    public String getNomeImpresso() { return nomeImpresso; }
    public void setNomeImpresso(String valor) { this.nomeImpresso = valor; }
    public String getBandeira() { return bandeira; }
    public void setBandeira(String valor) { this.bandeira = valor; }
    public String getCodigoSeguranca() { return codigoSeguranca; }
    public void setCodigoSeguranca(String valor) { this.codigoSeguranca = valor; }
    public boolean isPreferencial() { return preferencial; }
    public void setPreferencial(boolean valor) { this.preferencial = valor; }

}
