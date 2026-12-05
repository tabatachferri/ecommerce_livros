package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.TransacaoCliente;
import org.springframework.data.jpa.repository.JpaRepository;
/** Intervenção: persistência do módulo de clientes; consultas sempre relacionadas ao cadastro. */
public interface TransacaoClienteRepository extends JpaRepository<TransacaoCliente, Long> {
    java.util.List<TransacaoCliente> findByClienteIdOrderByDataHoraDesc(Long clienteId);
    // Intervenção: atualiza o histórico vinculado à compra sem inserir uma segunda venda no ranking.
    java.util.Optional<TransacaoCliente> findByPedidoId(Long pedidoId);
}
