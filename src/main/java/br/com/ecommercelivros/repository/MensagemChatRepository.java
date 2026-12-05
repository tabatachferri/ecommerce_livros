package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.MensagemChat;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
// Intervenção RNF0044: consultas sempre vinculadas ao cliente do contexto da sessão.
public interface MensagemChatRepository extends JpaRepository<MensagemChat,Long> {
    List<MensagemChat> findTop20ByClienteIdOrderByIdDesc(Long clienteId);
    Optional<MensagemChat> findByIdAndClienteId(Long id,Long clienteId);
}
