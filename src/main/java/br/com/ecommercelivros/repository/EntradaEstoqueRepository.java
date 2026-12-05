package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.EntradaEstoque;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface EntradaEstoqueRepository extends JpaRepository<EntradaEstoque, Long> {
    // Intervenção RF0054: reaproveita custo e fornecedor rastreáveis; não inventa dados para a entrada da devolução.
    java.util.Optional<EntradaEstoque> findFirstByLivroIdAndDataEntradaLessThanEqualOrderByDataEntradaDescIdDesc(
            Long livroId, java.time.LocalDate dataLimite);
}
