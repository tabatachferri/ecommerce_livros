package br.com.ecommercelivros.model;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;

/** Intervenção RN0044: mutex persistido serializa decisões de reserva entre processos conectados à mesma base. */
@Entity
public class ControleReserva {
    @Id
    private Long id;

    // Intervenção: a linha única é inicializada por data.sql; o serviço adquire seu bloqueio antes dos demais registros.
    public Long getId() { return id; }
    public void setId(Long valor) { id = valor; }
}
