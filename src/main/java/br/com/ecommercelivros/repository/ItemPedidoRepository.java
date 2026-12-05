package br.com.ecommercelivros.repository;

import br.com.ecommercelivros.model.ItemPedido;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

/** Intervenção RF0041: mantém a associação explícita entre as unidades escolhidas e a compra entregue de origem. */
public interface ItemPedidoRepository extends JpaRepository<ItemPedido, Long> {
    List<ItemPedido> findByPedidoIdOrderByIdAsc(Long pedidoId);
}
