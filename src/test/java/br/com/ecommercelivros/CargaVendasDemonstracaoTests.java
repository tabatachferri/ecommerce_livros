package br.com.ecommercelivros;

import br.com.ecommercelivros.config.CargaVendasDemonstracao;
import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.Cliente;
import br.com.ecommercelivros.service.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.core.annotation.Order;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.annotation.DirtiesContext;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import static org.junit.jupiter.api.Assertions.*;

/** Intervenção RF0055: executa a carga em PostgreSQL isolado, nunca no serviço pessoal da porta 5432.
 * Habilitar com -Dlivraria.teste-carga=true somente após preparar o cluster descartável da porta 55432. */
@EnabledIfSystemProperty(named="livraria.teste-carga", matches="true")
@ActiveProfiles({"postgres","demonstracao","carga-grafico"})
@SpringBootTest(properties={
    "spring.datasource.url=jdbc:postgresql://127.0.0.1:55432/ecommerce_livros",
    "spring.datasource.username=livraria_teste", "spring.datasource.password=",
    "livraria.carga-grafico.confirmada=true", "livraria.carrinho.agendamento-habilitado=false"
})
@DirtiesContext
class CargaVendasDemonstracaoTests {
    @Autowired JdbcTemplate jdbc;
    @Autowired CargaVendasDemonstracao carga;
    @Autowired HistoricoVendasService historico;
    private static Long clienteOriginalId;
    private static String senhaOriginalHash;

    @TestConfiguration
    static class Preexistente {
        // Intervenção: cliente anterior à carga permite comprovar que a operação é aditiva.
        @Bean @Order(0)
        ApplicationRunner prepararClienteOriginal(ClienteService cadastro) {
            return args -> {
                ClienteForm f=new ClienteForm(); f.setNome("Cliente preservado"); f.setGenero("Feminino");
                f.setCpf("16899535009"); f.setEmail("preservado@livraria.example");
                f.setDataNascimento(LocalDate.of(1990,1,1)); f.setTipoTelefone("Celular"); f.setDdd("11"); f.setTelefone("999998888");
                f.setSenha("Preservado@2026"); f.setConfirmacaoSenha(f.getSenha());
                EnderecoForm e=new EnderecoForm(); e.setApelido("Casa"); e.setTipoResidencia("Casa"); e.setTipoLogradouro("Rua");
                e.setLogradouro("Cliente original"); e.setNumero("1"); e.setBairro("Centro"); e.setCep("08700000");
                e.setCidade("Mogi das Cruzes"); e.setEstado("SP"); e.setPais("Brasil"); f.setEndereco(e);
                Cliente c=cadastro.cadastrar(f,"precondicao-teste-carga"); clienteOriginalId=c.getId(); senhaOriginalHash=c.getSenha();
            };
        }
    }

    @Test
    void cargaPreservaClienteAnteriorEAplicaBaixasReais() {
        assertEquals(2L,contar("cliente")); assertEquals(3L,contar("livro"));
        assertEquals(3L,contar("entrada_estoque")); assertEquals(12L,contar("pedido_compra"));
        assertEquals(8L,jdbc.queryForObject("SELECT count(*) FROM pedido_compra WHERE status='ENTREGUE'",Long.class));
        assertEquals(300L,jdbc.queryForObject("SELECT sum(quantidade) FROM entrada_estoque",Long.class));
        assertEquals(Map.of("Literatura",88,"Tecnologia",95,"História",97),
            jdbc.query("SELECT c.categorias,l.estoque FROM livro l JOIN livro_categorias c ON c.livro_id=l.id",
                rs -> { var valores=new java.util.HashMap<String,Integer>(); while(rs.next()) valores.put(rs.getString(1),rs.getInt(2)); return valores; }));
        assertEquals("Cliente preservado",jdbc.queryForObject("SELECT nome FROM cliente WHERE id=?",String.class,clienteOriginalId));
        assertEquals(senhaOriginalHash,jdbc.queryForObject("SELECT senha FROM cliente WHERE id=?",String.class,clienteOriginalId));
        assertEquals(4L,jdbc.queryForObject("SELECT count(DISTINCT status) FROM pedido_compra WHERE status<>'ENTREGUE'",Long.class));
    }

    @Test
    void repetirCargaNaoDuplicaCadastrosEstoquePedidosOuLogs() {
        long logsAntes=contar("log_operacao");
        carga.run(new DefaultApplicationArguments()); carga.run(new DefaultApplicationArguments());
        assertEquals(2L,contar("cliente")); assertEquals(3L,contar("livro"));
        assertEquals(3L,contar("entrada_estoque")); assertEquals(12L,contar("pedido_compra")); assertEquals(logsAntes,contar("log_operacao"));
    }

    @Test
    void graficoAgrupaValoresExatosDosEntreguesPorCategoriaEMes() {
        var resultado=historico.consultar(LocalDate.of(2026,1,1),LocalDate.of(2026,10,31),List.of("Literatura","Tecnologia","História"));
        assertEquals(10,resultado.meses().size()); assertEquals("01/2026",resultado.meses().getFirst()); assertEquals("10/2026",resultado.meses().getLast());
        var esperados=Map.of("Literatura",List.of(24,48,12,0,0,0,0,0,0,24),
            "Tecnologia",List.of(36,0,54,0,0,0,0,0,0,0),"História",List.of(0,24,48,0,0,0,0,0,0,0));
        for(var serie:resultado.series()) for(int i=0;i<10;i++)
            assertEquals(0,serie.valores().get(i).compareTo(BigDecimal.valueOf(esperados.get(serie.categoria()).get(i))));
        assertEquals(0,resultado.series().stream().flatMap(s -> s.valores().stream()).reduce(BigDecimal.ZERO,BigDecimal::add).compareTo(new BigDecimal("270.00")));
    }

    private long contar(String tabela) {
        // Intervenção: nomes são constantes do próprio teste, não entradas de usuário.
        return jdbc.queryForObject("SELECT count(*) FROM "+tabela,Long.class);
    }
}
