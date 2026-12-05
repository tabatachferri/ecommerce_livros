package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.Cliente;
import org.springframework.data.jpa.repository.JpaRepository;
/** Intervenção: persistência do módulo de clientes; consultas sempre relacionadas ao cadastro. */
public interface ClienteRepository extends JpaRepository<Cliente, Long>, org.springframework.data.jpa.repository.JpaSpecificationExecutor<Cliente> {
    // Intervenção: serializa escritas no mesmo cliente, evitando dois cartões preferenciais concorrentes.
    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @org.springframework.data.jpa.repository.Query("select c from Cliente c where c.id = :id")
    java.util.Optional<Cliente> buscarParaEscrita(@org.springframework.data.repository.query.Param("id") Long id);
    boolean existsByCpfAndIdNot(String cpf, Long id);
    boolean existsByEmailAndIdNot(String email, Long id);
}
