package br.com.ecommercelivros.config;
import org.springframework.stereotype.Component;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

/** Intervenção RF0055: compatibilidade idempotente dos pedidos anteriores ao snapshot de categorias.
 * Só para legados sem classificação registrada: utiliza o catálogo atual, sem alegar reconstruir a categoria antiga. */
@Component
public class CategoriasHistoricasConfig implements ApplicationRunner {
    private final JdbcTemplate jdbc;
    public CategoriasHistoricasConfig(JdbcTemplate jdbc) { this.jdbc=jdbc; }
    @Override @Transactional public void run(ApplicationArguments args) {
        jdbc.update("""
            INSERT INTO item_pedido_categoria(item_pedido_id,categoria)
            SELECT DISTINCT i.id,c.categorias FROM item_pedido i
            JOIN livro_categorias c ON c.livro_id=i.livro_id
            WHERE NOT EXISTS (SELECT 1 FROM item_pedido_categoria h WHERE h.item_pedido_id=i.id)
            """);
    }
}
