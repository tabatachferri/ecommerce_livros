package br.com.ecommercelivros.model;

import jakarta.persistence.*;
import java.util.LinkedHashSet;
import java.util.Set;
import org.springframework.data.domain.Persistable;

// Intervenção RNF0044 (IA): preferências declaradas pelo cliente complementam as compras concluídas.
@Entity
public class PreferenciaLeitura implements Persistable<Long> {
    // Correção: a preferência também compartilha um ID; a primeira gravação precisa de persist, não merge.
    @Transient private boolean novo=true;
    @Override public Long getId(){return clienteId;}
    @Override public boolean isNew(){return novo;}
    @PostLoad @PostPersist
    private void marcarPersistido(){novo=false;}
    @Id private Long clienteId;
    @MapsId @OneToOne(fetch=FetchType.LAZY, optional=false)
    @JoinColumn(name="cliente_id") private Cliente cliente;
    @ElementCollection
    @CollectionTable(name="preferencia_leitura_categoria",joinColumns=@JoinColumn(name="cliente_id"))
    @Column(name="categoria",nullable=false) private Set<String> categorias=new LinkedHashSet<>();
    @Column(length=1000) private String interesses="";
    public Long getClienteId(){return clienteId;}
    public void setCliente(Cliente cliente){this.cliente=cliente;this.clienteId=cliente.getId();}
    public Set<String> getCategorias(){return categorias;}
    public void setCategorias(Set<String> categorias){this.categorias=new LinkedHashSet<>(categorias);}
    public String getInteresses(){return interesses;}
    public void setInteresses(String interesses){this.interesses=interesses;}
}
