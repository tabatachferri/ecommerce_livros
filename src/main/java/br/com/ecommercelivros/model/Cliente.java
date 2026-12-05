package br.com.ecommercelivros.model;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
/** RF0021–RF0027: cadastro único com endereços e cartões relacionados, sem exclusão física. */
@Entity
public class Cliente {
    // Intervenção: propriedades explícitas mantêm os dados exigidos pelo DRS.
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String nome;

    private String genero;

    private String tipoTelefone;

    private String ddd;

    private String telefone;

    private LocalDate dataNascimento;
    @Column(nullable = false, unique = true)
    private String cpf;
    @Column(nullable = false, unique = true)
    private String email;
    @Column(nullable = false, length = 512)
    private String senha;

    private boolean ativo = true;
    @OneToMany(mappedBy = "cliente", cascade = CascadeType.ALL)
    private List<EnderecoCliente> enderecos = new ArrayList<>();
    @OneToMany(mappedBy = "cliente", cascade = CascadeType.ALL)
    private List<CartaoCliente> cartoes = new ArrayList<>();

    // Intervenção: acessores usados pelo JPA, Spring MVC e Thymeleaf.
    public Long getId() { return id; }
    public void setId(Long valor) { this.id = valor; }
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
    public LocalDate getDataNascimento() { return dataNascimento; }
    public void setDataNascimento(LocalDate valor) { this.dataNascimento = valor; }
    public String getCpf() { return cpf; }
    public void setCpf(String valor) { this.cpf = valor; }
    public String getEmail() { return email; }
    public void setEmail(String valor) { this.email = valor; }
    public String getSenha() { return senha; }
    public void setSenha(String valor) { this.senha = valor; }
    public boolean isAtivo() { return ativo; }
    public void setAtivo(boolean valor) { this.ativo = valor; }
    public List<EnderecoCliente> getEnderecos() { return enderecos; }
    public void setEnderecos(List<EnderecoCliente> valor) { this.enderecos = valor; }
    public List<CartaoCliente> getCartoes() { return cartoes; }
    public void setCartoes(List<CartaoCliente> valor) { this.cartoes = valor; }

}
