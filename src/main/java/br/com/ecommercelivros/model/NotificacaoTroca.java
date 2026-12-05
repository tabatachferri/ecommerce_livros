package br.com.ecommercelivros.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/** Intervenção RN0046: a autorização gera uma mensagem persistida e consultável pelo cliente da troca. */
@Entity
@Table(indexes=@Index(name="ix_notificacao_troca_cliente", columnList="cliente_id,id"))
public class NotificacaoTroca {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;
    // Intervenção: o vínculo único impede repetir a mensagem ao reenviar a autorização já concluída.
    @OneToOne(optional=false) @JoinColumn(unique=true)
    private PedidoTroca troca;
    @ManyToOne(optional=false)
    private Cliente cliente;
    @Column(nullable=false, length=800)
    private String mensagem;
    private LocalDateTime dataHora;

    // Intervenção: os acessores exibem somente a mensagem da própria cliente, sem inventar um canal obrigatório de envio.
    public Long getId() { return id; }
    public void setId(Long valor) { id = valor; }
    public PedidoTroca getTroca() { return troca; }
    public void setTroca(PedidoTroca valor) { troca = valor; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente valor) { cliente = valor; }
    public String getMensagem() { return mensagem; }
    public void setMensagem(String valor) { mensagem = valor; }
    public LocalDateTime getDataHora() { return dataHora; }
    public void setDataHora(LocalDateTime valor) { dataHora = valor; }
}
