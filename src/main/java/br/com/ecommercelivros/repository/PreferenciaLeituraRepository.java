package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.PreferenciaLeitura;
import org.springframework.data.jpa.repository.JpaRepository;
// Intervenção RNF0044: persistência das preferências no banco configurado, incluindo PostgreSQL.
public interface PreferenciaLeituraRepository extends JpaRepository<PreferenciaLeitura,Long> { }
