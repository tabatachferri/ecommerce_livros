package br.com.ecommercelivros.repository;

import br.com.ecommercelivros.model.ItemCarrinho;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

/** Intervenção RN0044: calcula disponibilidade sem confundir reserva temporária com a baixa física do estoque. */
public interface ItemCarrinhoRepository extends JpaRepository<ItemCarrinho, Long> {
    // Intervenção: projeção de três valores evita carregar clientes, carrinhos, livros e históricos para calcular o saldo.
    interface SaldoReserva {
        Long getItemId();
        String getCarrinhoId();
        int getQuantidade();
    }

    @Query("select i.id as itemId, i.carrinho.id as carrinhoId, i.quantidade as quantidade from ItemCarrinho i "
            + "where i.livro.id = :livro and i.reservaAtiva = true and i.retirado = false "
            + "and i.quantidade > 0 and i.carrinho.bloqueioAte > :agora order by i.id")
    List<SaldoReserva> saldosValidos(@Param("livro") Long livroId, @Param("agora") LocalDateTime agora);

    @Query("select coalesce(sum(i.quantidade), 0) from ItemCarrinho i where i.livro.id = :livro "
            + "and i.reservaAtiva = true and i.retirado = false and i.carrinho.bloqueioAte > :agora "
            + "and (:excluido is null or i.carrinho.id <> :excluido)")
    long quantidadeReservada(@Param("livro") Long livroId, @Param("excluido") String carrinhoExcluido,
                            @Param("agora") LocalDateTime agora);

    // Intervenção RN0032: em redução externa de estoque, as reservas anteriores têm prioridade verificável pelo ID da linha.
    @Query("select coalesce(sum(i.quantidade), 0) from ItemCarrinho i where i.livro.id = :livro "
            + "and i.reservaAtiva = true and i.retirado = false and i.carrinho.bloqueioAte > :agora and i.id < :item")
    long quantidadeReservadaAntes(@Param("livro") Long livroId, @Param("item") Long itemId,
                                 @Param("agora") LocalDateTime agora);

    // Intervenção RN0032: a manutenção consulta grupos inconsistentes, sem bloquear ou materializar todo o catálogo.
    @Query("select i.livro.id from ItemCarrinho i where i.reservaAtiva = true and i.retirado = false "
            + "and i.carrinho.bloqueioAte > :agora group by i.livro.id, i.livro.estoque, i.livro.ativo "
            + "having i.livro.ativo = false or sum(i.quantidade) > i.livro.estoque or min(i.quantidade) <= 0")
    List<Long> livrosComSaldoInconsistente(@Param("agora") LocalDateTime agora);

    @Query("select distinct i.carrinho.id from ItemCarrinho i where i.livro.id in :livros "
            + "and i.reservaAtiva = true and i.retirado = false and i.carrinho.bloqueioAte > :agora "
            + "and (i.carrinho.finalizado = false or exists (select p.id from PedidoCompra p "
            + "where p.carrinhoId = i.carrinho.id and p.status = 'EM PROCESSAMENTO' and p.reservaExpirada = false))")
    List<String> carrinhosComSaldoInconsistente(@Param("livros") List<Long> livros, @Param("agora") LocalDateTime agora);
}
