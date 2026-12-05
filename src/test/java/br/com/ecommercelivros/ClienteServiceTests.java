package br.com.ecommercelivros;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.BeanPropertyBindingResult;
import static org.junit.jupiter.api.Assertions.*;

/** Intervenção: complementa UI para comprovar hash, atomicidade e isolamento dos dados persistidos. */
@SpringBootTest
@org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
@ActiveProfiles("e2e")
@Transactional
class ClienteServiceTests {
    @Autowired org.springframework.test.web.servlet.MockMvc mvc;
    @Autowired jakarta.validation.Validator validador;
    @Autowired ClienteService service;
    @Autowired ClienteRepository clientes;
    @Autowired TransacaoClienteRepository transacoes;
    @Autowired ProtecaoDados protecao;

    // Fixture somente de teste; todas as propriedades exigidas pelo DRS são preenchidas.
    private ClienteForm form() {
        ClienteForm f = new ClienteForm(); f.setNome("Cliente de teste"); f.setCpf("52998224725");
        f.setEmail("cliente@exemplo.com"); f.setGenero("Feminino"); f.setDataNascimento(java.time.LocalDate.of(1990,1,1));
        f.setTipoTelefone("Celular"); f.setDdd("11"); f.setTelefone("999998888"); f.setSenha("Livraria@2026"); f.setConfirmacaoSenha(f.getSenha());
        EnderecoForm e = new EnderecoForm(); e.setApelido("Casa"); e.setTipoResidencia("Casa"); e.setTipoLogradouro("Rua"); e.setLogradouro("Flores");
        e.setNumero("1"); e.setBairro("Centro"); e.setCep("08700000"); e.setCidade("Mogi"); e.setEstado("SP"); e.setPais("Brasil"); f.setEndereco(e); return f;
    }

    @Test
    void rnf0033_hashComSaltNaoPersisteSenhaEmTexto() {
        ClienteForm f = form(); Cliente c = service.cadastrar(f, "teste-unitario");
        assertNotEquals(f.getSenha(), clientes.findById(c.getId()).orElseThrow().getSenha());
        assertTrue(protecao.confere(f.getSenha(), c.getSenha())); assertFalse(protecao.confere("errada", c.getSenha()));
        assertNotEquals(c.getSenha(), protecao.hash(f.getSenha()));
        assertTrue(service.logs(c.getId()).stream().noneMatch(l -> l.getDepois().contains(f.getSenha())));
    }

    @Test
    void rf0022_e_rf0023_preservamSenhaEnderecosEStatusNaEdicao() {
        Cliente c = service.cadastrar(form(), "teste-unitario"); String hash = c.getSenha();
        service.status(c.getId(), false, "teste-unitario"); ClienteForm alterado = service.formulario(c.getId()); alterado.setNome("Novo nome");
        service.alterar(c.getId(), alterado, "teste-unitario");
        assertFalse(service.buscar(c.getId()).isAtivo()); assertEquals(hash, service.buscar(c.getId()).getSenha());
        assertEquals(1, service.enderecos(c.getId()).size()); assertEquals("Novo nome", service.buscar(c.getId()).getNome());
    }

    @Test
    void rf0025_e_rn0027_consultamComprasReaisEIgnoramReprovadasNoRanking() {
        Cliente c = service.cadastrar(form(), "teste-unitario");
        for (String status : java.util.List.of("APROVADA", "ENTREGUE", "REPROVADA")) {
            TransacaoCliente t = new TransacaoCliente(); t.setCliente(c); t.setDataHora(java.time.LocalDateTime.now());
            t.setValor(new java.math.BigDecimal("25.00")); t.setStatus(status); t.setDescricao("Compra de teste"); transacoes.save(t);
        }
        assertEquals(3, service.transacoes(c.getId()).size()); assertEquals(2, service.ranking(c.getId()));
    }

    @Test
    void rf0028_senhaAtualIncorretaNaoAlteraHash() {
        Cliente c = service.cadastrar(form(), "teste-unitario"); String antes = c.getSenha();
        SenhaForm f = new SenhaForm(); f.setSenhaAtual("Errada@2026"); f.setSenha("NovaSenha@2026"); f.setConfirmacaoSenha(f.getSenha());
        BeanPropertyBindingResult errors = new BeanPropertyBindingResult(f, "form"); service.senha(c.getId(), f, errors, "teste-unitario");
        assertTrue(errors.hasFieldErrors("senhaAtual")); assertEquals(antes, service.buscar(c.getId()).getSenha());
    }

    // Cadastro: tipo do telefone ausente não falha na validação nem causa null pointer na persistência.
    @Test void tipoTelefoneOpcionalEEnderecoUnicoAtendeAsTresFinalidades(){
        var f=form();f.setTipoTelefone(null);
        assertTrue(validador.validate(f).isEmpty());
        var erros=new BeanPropertyBindingResult(f,"form");service.validar(f,null,erros);assertFalse(erros.hasErrors());
        var c=service.cadastrar(f,"teste-cadastro");var lista=service.enderecos(c.getId());
        assertEquals("",c.getTipoTelefone());assertEquals(1,lista.size());
        assertTrue(lista.getFirst().isResidencial());assertTrue(lista.getFirst().isCobranca());assertTrue(lista.getFirst().isEntrega());
    }

    // RN0021/RN0022: os dois adicionais são persistidos com finalidades separadas.
    @Test void cadastroComCobrancaEEntregaDiferentes(){
        var f=form();f.setUsarOutraCobranca(true);f.setUsarOutraEntrega(true);
        var cobranca=form().getEndereco();cobranca.setApelido("Cobrança separada");f.setEnderecoCobranca(cobranca);
        var entrega=form().getEndereco();entrega.setApelido("Entrega separada");f.setEnderecoEntrega(entrega);
        var erros=new BeanPropertyBindingResult(f,"form");service.validar(f,null,erros);assertFalse(erros.hasErrors());
        var c=service.cadastrar(f,"teste-cadastro");var lista=service.enderecos(c.getId());assertEquals(3,lista.size());
        assertEquals(1,lista.stream().filter(EnderecoCliente::isCobranca).count());
        assertEquals(1,lista.stream().filter(EnderecoCliente::isEntrega).count());
        assertEquals("Cobrança separada",lista.stream().filter(EnderecoCliente::isCobranca).findFirst().orElseThrow().getApelido());
        assertEquals("Entrega separada",lista.stream().filter(EnderecoCliente::isEntrega).findFirst().orElseThrow().getApelido());
    }

    // Cadastro: adicionais desmarcados não são exigidos; marcados vazios são rejeitados pelo servidor.
    @Test void validaSomenteEnderecosAdicionaisSelecionados(){
        var f=form();f.setEnderecoCobranca(new EnderecoForm());
        var erros=new BeanPropertyBindingResult(f,"form");service.validar(f,null,erros);assertFalse(erros.hasErrors());
        f.setUsarOutraCobranca(true);service.validar(f,null,erros);assertTrue(erros.hasFieldErrors("enderecoCobranca.cep"));
        f.setUsarOutraEntrega(true);service.validar(f,null,erros);assertTrue(erros.hasFieldErrors("enderecoEntrega"));
    }

    // Cadastro: renderiza selects e adicionais desabilitados sem depender da IA ou do PostgreSQL pessoal.
    @Test void formularioApresentaOpcoesECamposFacultativos() throws Exception {
        var html=mvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get("/cadastro"))
            .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.status().isOk())
            .andReturn().getResponse().getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        assertTrue(html.contains("<select id=\"genero\""));
        assertTrue(html.contains("data-estado=\"endereco\""));assertTrue(html.contains("data-cidade=\"endereco\""));
        assertTrue(html.contains("Cadastrar outro endereço para cobrança"));
        assertTrue(html.matches("(?s).*<fieldset id=\"enderecoCobranca\"[^>]*disabled[^>]*>.*"));
        assertTrue(html.matches("(?s).*<fieldset id=\"enderecoEntrega\"[^>]*disabled[^>]*>.*"));
        assertFalse(html.matches("(?s).*<input[^>]*id=\"tipoTelefone\"[^>]*required[^>]*>.*"));
    }
}
