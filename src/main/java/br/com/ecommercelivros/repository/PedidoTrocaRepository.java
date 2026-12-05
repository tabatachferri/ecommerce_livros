package br.com.ecommercelivros.repository;

import br.com.ecommercelivros.model.PedidoTroca;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

/** Intervenção: consulta unidades já comprometidas e serializa autorização/recebimento sem duplicar seus efeitos. */
public interface PedidoTrocaRepository extends JpaRepository<PedidoTroca, Long> {
    List<PedidoTroca> findByPedidoCompraIdOrderByIdAsc(Long pedidoId);
    List<PedidoTroca> findByChaveSolicitacaoOrderByIdAsc(String chave);
    List<PedidoTroca> findByPedidoCompraClienteIdOrderByIdDesc(Long clienteId);
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select t from PedidoTroca t where t.id = :id")
    Optional<PedidoTroca> bloquear(@Param("id") Long id);
}
