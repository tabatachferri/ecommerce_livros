package br.com.ecommercelivros.config;

import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.*;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.transaction.PlatformTransactionManager;
import java.math.BigDecimal;
import java.time.LocalDateTime;

/** Intervenção: apenas cupons são pré-carregados, conforme exceção expressa no enunciado.
 * Livros, clientes, cartões, endereços e estoque da suíte são preparados pela interface. */
@Configuration
@Profile({"e2e", "demonstracao"})
public class CuponsDemonstracao {
    @Bean
    ApplicationRunner cuponsDaApresentacao(CupomRepository cupons, LogOperacaoRepository logs, PlatformTransactionManager manager) {
        return args -> new TransactionTemplate(manager).executeWithoutResult(tx -> {
            // Intervenção: lotes independentes permitem repetir os testes sem reutilizar um cupom gasto.
            for(int lote=1;lote<=50;lote++) for(int valor:new int[]{20,30,35,40,50}) {
                carregar(cupons,logs,"DEMO-T"+valor+"-"+lote,"TROCA",valor);
            }
            carregar(cupons,logs,"DEMO-P5","PROMOCIONAL",5);
            carregar(cupons,logs,"DEMO-P3","PROMOCIONAL",3);
        });
    }
    private void carregar(CupomRepository repo, LogOperacaoRepository logs, String codigo, String tipo, int valor) {
        if(repo.bloquear(codigo).isPresent()) return;
        Cupom c=new Cupom(); c.setCodigo(codigo); c.setTipo(tipo); c.setValor(new BigDecimal(valor).setScale(2)); repo.save(c);
        // RNF0012: carga inicial também informa origem, data/hora e valor cadastrado.
        LogOperacao l=new LogOperacao(); l.setUsuario("carga-demonstracao"); l.setDataHora(LocalDateTime.now()); l.setOperacao("CARREGAR_CUPOM");
        l.setReferencia(codigo); l.setAntes(""); l.setDepois("tipo="+tipo+"; valor="+c.getValor()+"; utilizado=false"); logs.save(l);
    }
}
