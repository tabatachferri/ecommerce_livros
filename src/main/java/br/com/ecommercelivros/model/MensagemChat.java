package br.com.ecommercelivros.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

// Intervenção RNF0044 (IA): cada interação conserva resposta real, modelo e contexto usado, permitindo rastrear o treinamento.
@Entity
@Table(indexes=@Index(name="idx_chat_cliente",columnList="cliente_id,id"))
public class MensagemChat {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
    @ManyToOne(fetch=FetchType.LAZY,optional=false) private Cliente cliente;
    @Column(nullable=false,length=2000) private String pergunta;
    @Column(nullable=false,columnDefinition="text") private String resposta;
    @Column(nullable=false,columnDefinition="text") private String contexto;
    @Column(nullable=false) private String modelo;
    @Column(nullable=false) private LocalDateTime dataHora;
    public Long getId(){return id;}
    public Cliente getCliente(){return cliente;}
    public void setCliente(Cliente cliente){this.cliente=cliente;}
    public String getPergunta(){return pergunta;}
    public void setPergunta(String pergunta){this.pergunta=pergunta;}
    public String getResposta(){return resposta;}
    public void setResposta(String resposta){this.resposta=resposta;}
    public String getContexto(){return contexto;}
    public void setContexto(String contexto){this.contexto=contexto;}
    public String getModelo(){return modelo;}
    public void setModelo(String modelo){this.modelo=modelo;}
    public LocalDateTime getDataHora(){return dataHora;}
    public void setDataHora(LocalDateTime dataHora){this.dataHora=dataHora;}
}
