package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.BandeiraCartao;
import org.springframework.data.jpa.repository.JpaRepository;
/** Intervenção: somente bandeiras existentes no domínio podem ser associadas ao cartão. */
public interface BandeiraCartaoRepository extends JpaRepository<BandeiraCartao, String> {}
