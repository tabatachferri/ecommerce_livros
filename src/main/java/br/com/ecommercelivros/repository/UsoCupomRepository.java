package br.com.ecommercelivros.repository;

import br.com.ecommercelivros.model.UsoCupom;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

/** Intervenção: comprova o proprietário de créditos usados em pedidos anteriores a este incremento. */
public interface UsoCupomRepository extends JpaRepository<UsoCupom,Long> {
    @Query("select distinct u.pedido.id from UsoCupom u where u.cupom.id = :id and u.pedido.status <> 'REPROVADA'")
    List<Long> pedidosNaoReprovados(@Param("id") Long cupomId);
}
