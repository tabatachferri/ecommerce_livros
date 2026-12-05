package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.CartaoCliente;
import org.springframework.data.jpa.repository.JpaRepository;
/** Intervenção: persistência do módulo de clientes; consultas sempre relacionadas ao cadastro. */
public interface CartaoClienteRepository extends JpaRepository<CartaoCliente, Long> {
    java.util.List<CartaoCliente> findByClienteIdOrderByIdAsc(Long clienteId);
}
