package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.LogCliente;
import org.springframework.data.jpa.repository.JpaRepository;
/** Intervenção: persistência do módulo de clientes; consultas sempre relacionadas ao cadastro. */
public interface LogClienteRepository extends JpaRepository<LogCliente, Long> {
    java.util.List<LogCliente> findByClienteIdOrderByIdDesc(Long clienteId);
}
