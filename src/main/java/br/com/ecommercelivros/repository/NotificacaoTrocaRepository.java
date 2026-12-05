package br.com.ecommercelivros.repository;

import br.com.ecommercelivros.model.NotificacaoTroca;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

/** Intervenção RN0046: a caixa de mensagens consulta somente notificações vinculadas ao cliente informado pelo servidor. */
public interface NotificacaoTrocaRepository extends JpaRepository<NotificacaoTroca, Long> {
    List<NotificacaoTroca> findByClienteIdOrderByIdDesc(Long clienteId);
    Optional<NotificacaoTroca> findByTrocaId(Long trocaId);
    long countByTrocaId(Long trocaId);
}
