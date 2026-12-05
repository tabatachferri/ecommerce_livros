package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.CarrinhoCompra;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface CarrinhoCompraRepository extends JpaRepository<CarrinhoCompra, String> {
    @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("select c from CarrinhoCompra c where c.id = :id")
    java.util.Optional<CarrinhoCompra> bloquear(@org.springframework.data.repository.query.Param("id") String id);

    // Intervenção RN0044: seleciona somente carrinhos que precisam de aviso, expiração ou recuperação de reserva legada.
    @Query("select c.id from CarrinhoCompra c where "
            + "(c.finalizado = false or exists (select p.id from PedidoCompra p where p.carrinhoId = c.id "
            + "and p.status = 'EM PROCESSAMENTO' and p.reservaExpirada = false)) "
            + "and exists (select i.id from ItemCarrinho i where i.carrinho = c and i.retirado = false) "
            + "and (((c.finalizado = false or c.ultimaInclusaoEm is not null) and c.bloqueioAte is null) or c.bloqueioAte <= :agora "
            + "or (c.bloqueioAte <= :limiteAviso and (c.avisoReserva is null or c.avisoReserva not like :avisoRegistrado)) "
            + "or ((c.finalizado = false or c.bloqueioAte is not null) and exists "
            + "(select j.id from ItemCarrinho j where j.carrinho = c and j.retirado = false and j.reservaAtiva = false)))")
    java.util.List<String> candidatosRevisao(@org.springframework.data.repository.query.Param("agora") java.time.LocalDateTime agora,
                                            @org.springframework.data.repository.query.Param("limiteAviso") java.time.LocalDateTime limiteAviso,
                                            @org.springframework.data.repository.query.Param("avisoRegistrado") String avisoRegistrado);
}
