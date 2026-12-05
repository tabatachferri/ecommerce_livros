package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.Fornecedor;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface FornecedorRepository extends JpaRepository<Fornecedor, String> {  }
