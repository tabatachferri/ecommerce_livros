package br.com.ecommercelivros.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;
import org.springframework.data.domain.Persistable;

// Intervenção RNF0044 (IA): uma avaliação por resposta, atualizável, permanece vinculada à interação que a originou.
@Entity
public class FeedbackChat implements Persistable<Long> {
    // Correção: o ID compartilhado já existe antes da primeira gravação.
    // Informa explicitamente ao Spring Data quando deve inserir, evitando merge de uma avaliação inexistente.
    @Transient private boolean novo=true;
    @Override public Long getId(){return mensagemId;}
    @Override public boolean isNew(){return novo;}
    @PostLoad @PostPersist
    private void marcarPersistido(){novo=false;}
    @Id private Long mensagemId;
    @MapsId @OneToOne(fetch=FetchType.LAZY,optional=false)
    @JoinColumn(name="mensagem_id") private MensagemChat mensagem;
    @Column(nullable=false) private boolean util;
    @Column(length=2000) private String correcao="";
    @Column(nullable=false) private LocalDateTime dataHora;
    public Long getMensagemId(){return mensagemId;}
    public void setMensagem(MensagemChat mensagem){this.mensagem=mensagem;this.mensagemId=mensagem.getId();}
    public boolean isUtil(){return util;}
    public void setUtil(boolean util){this.util=util;}
    public String getCorrecao(){return correcao;}
    public void setCorrecao(String correcao){this.correcao=correcao;}
    public void setDataHora(LocalDateTime dataHora){this.dataHora=dataHora;}
}
