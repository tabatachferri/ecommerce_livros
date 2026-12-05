package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.PedidoCompra;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface PedidoCompraRepository extends JpaRepository<PedidoCompra, Long> {
    java.util.Optional<PedidoCompra> findByCarrinhoId(String id);
    java.util.List<PedidoCompra> findByClienteIdOrderByIdDesc(Long id);
    // Intervenção: serializa validações do mesmo pedido para impedir aprovação/baixa duplicadas.
    @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("select p from PedidoCompra p where p.id = :id")
    java.util.Optional<PedidoCompra> bloquear(@org.springframework.data.repository.query.Param("id") Long id);
}
