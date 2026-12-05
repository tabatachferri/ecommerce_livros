package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.FeedbackChat;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
// Intervenção RNF0044: recupera avaliações apenas das mensagens do cliente selecionado.
public interface FeedbackChatRepository extends JpaRepository<FeedbackChat,Long> {
    List<FeedbackChat> findByMensagem_Cliente_Id(Long clienteId);
}
