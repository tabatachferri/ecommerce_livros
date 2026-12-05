package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.EnderecoCliente;
import org.springframework.data.jpa.repository.JpaRepository;
/** Intervenção: persistência do módulo de clientes; consultas sempre relacionadas ao cadastro. */
public interface EnderecoClienteRepository extends JpaRepository<EnderecoCliente, Long> {
    java.util.List<EnderecoCliente> findByClienteIdOrderByIdAsc(Long clienteId);
}
