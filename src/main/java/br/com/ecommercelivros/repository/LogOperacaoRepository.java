package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.LogOperacao;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface LogOperacaoRepository extends JpaRepository<LogOperacao, Long> { java.util.List<LogOperacao> findTop100ByOrderByIdDesc(); }
