package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.Cupom;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface CupomRepository extends JpaRepository<Cupom, Long> {
    @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE) @Query("select c from Cupom c where c.codigo = :codigo") java.util.Optional<Cupom> bloquear(@org.springframework.data.repository.query.Param("codigo") String codigo);
    // Intervenção RF0045: a área de compras consulta somente os cupons vinculados ao próprio cliente.
    java.util.List<Cupom> findByClienteIdOrderByIdDesc(Long clienteId);
}
