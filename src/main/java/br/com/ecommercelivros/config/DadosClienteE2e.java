package br.com.ecommercelivros.config;
import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.service.ClienteService;
import br.com.ecommercelivros.repository.TransacaoClienteRepository;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.context.annotation.Bean;
import org.springframework.boot.ApplicationRunner;

/** Intervenção: fixtures de compras exclusivamente no banco em memória do perfil e2e. */
@Configuration
@Profile("e2e")
public class DadosClienteE2e {
    // Intervenção RF0055: o cliente da massa base precede a preparação dos pedidos históricos.
    @Bean @org.springframework.core.annotation.Order(0)
    ApplicationRunner carregarComprasDeTeste(ClienteService service, TransacaoClienteRepository transacoes) {
        return args -> {
            ClienteForm f = new ClienteForm(); f.setNome("Cliente histórico de teste"); f.setGenero("Feminino");
            f.setCpf("16899535009"); f.setEmail("historico@exemplo.com"); f.setDataNascimento(java.time.LocalDate.of(1990,1,1));
            f.setTipoTelefone("Celular"); f.setDdd("11"); f.setTelefone("999998888"); f.setSenha("Historico@2026"); f.setConfirmacaoSenha(f.getSenha());
            EnderecoForm e = new EnderecoForm(); e.setApelido("Casa"); e.setTipoResidencia("Casa"); e.setTipoLogradouro("Rua"); e.setLogradouro("Flores");
            e.setNumero("1"); e.setBairro("Centro"); e.setCep("08700000"); e.setCidade("Mogi"); e.setEstado("SP"); e.setPais("Brasil"); f.setEndereco(e);
            Cliente c = service.cadastrar(f, "fixture-e2e");
            // RF0025/RN0027: dados aprovados e reprovados permitem verificar lista e cálculo do ranking.
            for (String status : java.util.List.of("APROVADA", "ENTREGUE", "REPROVADA")) {
                TransacaoCliente t = new TransacaoCliente(); t.setCliente(c); t.setDataHora(java.time.LocalDateTime.now());
                t.setValor(new java.math.BigDecimal("25.00")); t.setStatus(status); t.setDescricao("Compra de teste " + status); transacoes.save(t);
            }
        };
    }
}
