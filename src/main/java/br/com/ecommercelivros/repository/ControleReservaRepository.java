package br.com.ecommercelivros.repository;

import br.com.ecommercelivros.model.ControleReserva;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

import java.util.Optional;

/** Intervenção: a trava pertence ao banco, evitando que instâncias diferentes vendam a mesma disponibilidade. */
public interface ControleReservaRepository extends JpaRepository<ControleReserva, Long> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select c from ControleReserva c where c.id = 1")
    Optional<ControleReserva> bloquear();
}
