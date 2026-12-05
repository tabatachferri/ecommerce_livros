package br.com.ecommercelivros.repository;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import java.util.Collections;
import java.util.ArrayList;
import java.sql.SQLException;
import java.sql.Timestamp;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.stereotype.Repository;

/** Intervenção RF0055/RNF0011: agrega no banco, sem carregar pedidos, livros ou campos pessoais na memória. */
@Repository
public class HistoricoVendasRepository {
    // Intervenção RNF0011: binding JDBC explícito evita descoberta de tipos e análise de parâmetros nomeados na primeira agregação.
    private final JdbcTemplate jdbc;
    public HistoricoVendasRepository(JdbcTemplate jdbc) { this.jdbc=jdbc; }
    public record Linha(int ano, int mes, String categoria, BigDecimal valor) { }
    public List<String> categorias() {
        // Intervenção: inclui categorias históricas mesmo se o catálogo tiver sido alterado depois da venda.
        return jdbc.queryForList("SELECT categoria FROM item_pedido_categoria UNION SELECT categorias FROM livro_categorias ORDER BY 1",String.class);
    }
    public List<Linha> consultar(LocalDateTime inicio, LocalDateTime fimExclusivo, List<String> categorias) {
        // Intervenção RF0055: parâmetros vinculados, fim inclusivo por dia e apenas o estado ENTREGUE atual.
        // O total de produtos usa quantidade e preço históricos; não rateia frete nem altera valores por cupons.
        // Intervenção: constrói somente placeholders; datas e categorias continuam vinculadas com segurança.
        String placeholders=String.join(",",Collections.nCopies(categorias.size(),"?"));
        String sql="""
            SELECT EXTRACT(YEAR FROM p.data_hora) AS ano, EXTRACT(MONTH FROM p.data_hora) AS mes,
                   c.categoria, SUM(i.quantidade * i.preco_unitario) AS valor
            FROM pedido_compra p JOIN item_pedido i ON i.pedido_id=p.id
            JOIN item_pedido_categoria c ON c.item_pedido_id=i.id
            WHERE p.status='ENTREGUE' AND p.data_hora>=? AND p.data_hora<?
                  AND c.categoria IN (__CATEGORIAS__)
            GROUP BY EXTRACT(YEAR FROM p.data_hora), EXTRACT(MONTH FROM p.data_hora), c.categoria
            ORDER BY ano, mes, c.categoria
            """.replace("__CATEGORIAS__",placeholders);
        // Intervenção RNF0011: executa a agregação com JDBC preparado, sem descoberta tardia de callbacks e tipos.
        // O pool continua gerenciado pelo Spring; try-with-resources devolve a conexão mesmo em caso de erro.
        try(var conexao=jdbc.getDataSource().getConnection();var ps=conexao.prepareStatement(sql)) {
            ps.setTimestamp(1,Timestamp.valueOf(inicio));ps.setTimestamp(2,Timestamp.valueOf(fimExclusivo));
            for(int i=0;i<categorias.size();i++) ps.setString(i+3,categorias.get(i));
            var linhas=new ArrayList<Linha>();
            try(var rs=ps.executeQuery()) {
                while(rs.next()) linhas.add(new Linha(rs.getInt("ano"),rs.getInt("mes"),rs.getString("categoria"),rs.getBigDecimal("valor")));
            }
            return linhas;
        } catch(SQLException ex) {
            throw new DataAccessResourceFailureException("Não foi possível consultar o histórico de vendas.",ex);
        }
    }
}
