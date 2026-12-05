package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.Livro;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface LivroRepository extends JpaRepository<Livro, Long> { @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE) @Query("select l from Livro l where l.id = :id") java.util.Optional<Livro> bloquear(@org.springframework.data.repository.query.Param("id") Long id); }
