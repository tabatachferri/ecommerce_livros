package br.com.ecommercelivros.repository;
import br.com.ecommercelivros.model.GrupoPrecificacao;
import org.springframework.data.jpa.repository.*;
/** Intervenção: consulta persistente e bloqueio transacional quando necessário. */
public interface GrupoPrecificacaoRepository extends JpaRepository<GrupoPrecificacao, String> {  }
