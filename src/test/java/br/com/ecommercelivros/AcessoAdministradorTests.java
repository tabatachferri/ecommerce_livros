package br.com.ecommercelivros;

import br.com.ecommercelivros.service.AcessoAdministrador;
import br.com.ecommercelivros.service.ProtecaoDados;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/** Intervenção RF0039/RF0040: confere autenticação e autorização reais no MVC, sem escolher um perfil pelo navegador. */
// Correção: credenciais sintéticas têm prioridade sobre variáveis do terminal usadas na execução pessoal.
// A configuração administrativa da aplicação não é alterada por estes testes.
@SpringBootTest(properties = {
    "livraria.admin.usuario=admin.hf",
    "livraria.admin.senha-hash=pbkdf2$210000$ZW50cmVnYS1lMmUtMjAyNg==$5SQNYuErPHWXgOh52Jn0AXaA+W8q0AT+TiZGqdZiryg="
})
@AutoConfigureMockMvc
@ActiveProfiles("e2e")
class AcessoAdministradorTests {
    private static final String USUARIO = "admin.hf";
    private static final String SENHA = "Entrega@2026";
    private static final String DESPACHAR = "/admin/pedidos/987654321/despachar";
    private static final String ENTREGAR = "/admin/pedidos/987654321/confirmar-entrega";

    @Autowired MockMvc mvc;
    @Autowired AcessoAdministrador acesso;
    @Autowired ProtecaoDados protecao;

    // RNF0044: um cliente sem identidade administrativa não baixa dados de vários clientes.
    @Test void treinamentoChatExigeAdministrador() throws Exception {
        mvc.perform(get("/admin/chatbot/dados-treinamento")).andExpect(status().isForbidden());
    }

    // RNF0044: autenticado, recebe a pré-condição de massa; nenhuma venda ou avaliação é fabricada.
    @Test void treinamentoChatInformaMassaInsuficienteAoAdministrador() throws Exception {
        mvc.perform(get("/admin/chatbot/dados-treinamento").session(autenticar()))
            .andExpect(status().isBadRequest()).andExpect(content().string(org.hamcrest.Matchers.containsString("dois clientes")));
    }

    // Intervenção RF0042/RF0043/RF0044: nem consulta nem escrita de trocas aceitam uma sessão sem administrador.
    @Test
    void trocas_rejeitaConsultaEComandosSemIdentidadeAdministrativa() throws Exception {
        mvc.perform(get("/admin/trocas")).andExpect(status().isForbidden());
        mvc.perform(post("/admin/trocas/987654321/autorizar")).andExpect(status().isForbidden());
        mvc.perform(post("/admin/trocas/987654321/receber").param("retornarEstoque", "true"))
                .andExpect(status().isForbidden());
    }

    // Intervenção: protege também os comandos enviados diretamente, mesmo quando a sessão já autenticou o administrador.
    @Test
    void trocas_exigeTokenNosComandosMasPermiteConsultaAutenticada() throws Exception {
        MockHttpSession session = autenticar();
        mvc.perform(get("/admin/trocas").session(session)).andExpect(status().isOk()).andExpect(view().name("admin-trocas"));
        for (String acao : java.util.List.of("autorizar", "receber")) {
            mvc.perform(post("/admin/trocas/987654321/" + acao).session(session).param("retornarEstoque", "true"))
                    .andExpect(status().isForbidden());
            mvc.perform(post("/admin/trocas/987654321/" + acao).session(session).param("_csrf", "invalido"))
                    .andExpect(status().isForbidden());
        }
    }

    // Intervenção RF0044: omitir a decisão de reentrada apresenta erro de regra, sem confirmar um recebimento.
    @Test
    void trocas_recebimentoExigeDecisaoExplicitaDoAdministrador() throws Exception {
        MockHttpSession session = autenticar();
        mvc.perform(post("/admin/trocas/987654321/receber").session(session).param("_csrf", acesso.token(request(session))))
                .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/admin/trocas"))
                .andExpect(flash().attribute("erroTroca", org.hamcrest.Matchers.containsString("Informe se")));
    }

    // Intervenção: o token é obtido do formulário real e a sessão é a mesma utilizada no login.
    private MvcResult formulario() throws Exception {
        return mvc.perform(get("/admin/acesso"))
                .andExpect(status().isOk()).andExpect(view().name("admin-acesso"))
                .andExpect(model().attributeExists("adminCsrf")).andReturn();
    }

    private String token(MvcResult resultado) {
        return (String) resultado.getModelAndView().getModel().get("adminCsrf");
    }

    private MockHttpSession autenticar() throws Exception {
        MvcResult formulario = formulario();
        MockHttpSession session = (MockHttpSession) formulario.getRequest().getSession(false);
        mvc.perform(post("/admin/acesso").session(session).param("usuario", USUARIO)
                        .param("senha", SENHA).param("_csrf", token(formulario)))
                .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/admin/pedidos"));
        return session;
    }

    private MockHttpServletRequest request(MockHttpSession session) {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setSession(session);
        return request;
    }

    @Test
    void rf0039_rf0040_loginCorretoGiraSessaoETokenEMantemIdentidadeVerificada() throws Exception {
        MvcResult formulario = formulario();
        MockHttpSession session = (MockHttpSession) formulario.getRequest().getSession(false);
        String idAnterior = session.getId();
        String tokenAnterior = token(formulario);
        mvc.perform(post("/admin/acesso").session(session).param("usuario", USUARIO)
                        .param("senha", SENHA).param("_csrf", tokenAnterior))
                .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/admin/pedidos"));
        assertNotEquals(idAnterior, session.getId());
        assertNotEquals(tokenAnterior, acesso.token(request(session)));
        assertEquals(USUARIO, acesso.usuario(request(session)));
        mvc.perform(get("/admin/acesso").session(session))
                .andExpect(model().attribute("adminUsuario", USUARIO))
                .andExpect(content().string(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString(SENHA))));
    }

    @Test
    void rf0039_rf0040_credenciaisInvalidasNaoConcedemAcessoNemRetornamSenha() throws Exception {
        MvcResult formulario = formulario();
        MockHttpSession session = (MockHttpSession) formulario.getRequest().getSession(false);
        mvc.perform(post("/admin/acesso").session(session).param("usuario", USUARIO)
                        .param("senha", "SenhaErrada@2026").param("_csrf", token(formulario)))
                .andExpect(status().isUnauthorized()).andExpect(view().name("admin-acesso"))
                .andExpect(model().attributeExists("erroAcesso"))
                .andExpect(content().string(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("SenhaErrada@2026"))));
        assertNull(acesso.usuario(request(session)));
        mvc.perform(post(DESPACHAR).session(session).param("_csrf", acesso.token(request(session))))
                .andExpect(status().isForbidden());
    }

    @Test
    void rf0039_rf0040_usuarioDiferenteComSenhaCorretaNaoConcedePerfil() throws Exception {
        MvcResult formulario = formulario();
        MockHttpSession session = (MockHttpSession) formulario.getRequest().getSession(false);
        mvc.perform(post("/admin/acesso").session(session).param("usuario", "cliente")
                        .param("senha", SENHA).param("_csrf", token(formulario)))
                .andExpect(status().isUnauthorized());
        assertNull(acesso.usuario(request(session)));
    }

    @Test
    void rf0039_rf0040_loginSemTokenERejeitado() throws Exception {
        mvc.perform(post("/admin/acesso").param("usuario", USUARIO).param("senha", SENHA))
                .andExpect(status().isForbidden()).andExpect(view().name("admin-acesso"))
                .andExpect(model().attributeExists("erroAcesso"));
    }

    @Test
    void rf0039_rf0040_comandosSemSessaoAdministrativaRetornam403MesmoComPerfilForjado() throws Exception {
        for (String comando : new String[]{DESPACHAR, ENTREGAR}) {
            mvc.perform(post(comando).param("perfil", "ADMIN").param("usuario", USUARIO))
                    .andExpect(status().isForbidden()).andExpect(view().name("admin-acesso"))
                    .andExpect(model().attributeExists("erroAcesso"));
        }
    }

    @Test
    void rf0039_rf0040_administradorSemTokenOuComTokenErradoNaoExecutaComandos() throws Exception {
        MockHttpSession session = autenticar();
        for (String comando : new String[]{DESPACHAR, ENTREGAR}) {
            mvc.perform(post(comando).session(session)).andExpect(status().isForbidden());
            mvc.perform(post(comando).session(session).param("_csrf", "token-forjado"))
                    .andExpect(status().isForbidden());
        }
        assertEquals(USUARIO, acesso.usuario(request(session)));
    }

    @Test
    void rf0039_rf0040_tokenDeOutraSessaoOuAnteriorAoLoginNaoAutoriza() throws Exception {
        MvcResult formulario = formulario();
        String tokenAnterior = token(formulario);
        MockHttpSession session = (MockHttpSession) formulario.getRequest().getSession(false);
        mvc.perform(post("/admin/acesso").session(session).param("usuario", USUARIO)
                        .param("senha", SENHA).param("_csrf", tokenAnterior))
                .andExpect(status().is3xxRedirection());
        mvc.perform(post(DESPACHAR).session(session).param("_csrf", tokenAnterior))
                .andExpect(status().isForbidden());
        String tokenOutraSessao = token(formulario());
        mvc.perform(post(ENTREGAR).session(session).param("_csrf", tokenOutraSessao))
                .andExpect(status().isForbidden());
    }

    @Test
    void rf0039_rf0040_tokenCorretoEncaminhaAoServicoETrataPedidoInexistente() throws Exception {
        MockHttpSession session = autenticar();
        for (String comando : new String[]{DESPACHAR, ENTREGAR}) {
            // Intervenção: o ID inexistente distingue autorização aceita de uma alteração de pedido indevida.
            mvc.perform(post(comando).session(session).param("_csrf", acesso.token(request(session))))
                    .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/admin/pedidos"))
                    .andExpect(flash().attributeExists("erroEntrega"));
        }
    }

    @Test
    void rf0039_rf0040_logoutSemTokenNaoEncerraSessaoMasLogoutCorretoRevogaAcesso() throws Exception {
        MockHttpSession session = autenticar();
        mvc.perform(post("/admin/sair").session(session)).andExpect(status().isForbidden());
        assertEquals(USUARIO, acesso.usuario(request(session)));
        mvc.perform(post("/admin/sair").session(session).param("_csrf", acesso.token(request(session))))
                .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/admin/acesso"));
        assertTrue(session.isInvalid());
        mvc.perform(post(DESPACHAR)).andExpect(status().isForbidden());
    }

    @Test
    void rf0039_rf0040_ambienteSemCredenciaisConfiguradasNaoTemSenhaPadrao() {
        // Intervenção: verifica a configuração vazia do perfil comum, sem depender das credenciais sintéticas e2e.
        AcessoAdministrador desabilitado = new AcessoAdministrador(protecao, "", "");
        MockHttpServletRequest request = new MockHttpServletRequest();
        assertFalse(desabilitado.configurado());
        assertFalse(desabilitado.autenticar(USUARIO, SENHA, request));
        assertNull(desabilitado.usuario(request));
    }

    @Test
    void acessoAdministrativoNaoAcrescentaTokenAosRedirecionamentosDoCliente() throws Exception {
        // Intervenção: o modelo de autenticação fica restrito às telas administrativas, sem vazar token nas URLs antigas.
        mvc.perform(get("/pedido")).andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/carrinho"));
    }

    @Test
    void controleDeRelogioNaoExisteForaDoPerfilExclusivoDeReservas() throws Exception {
        // Intervenção: e2e comum e produção não oferecem o endpoint que avança prazos nos testes temporais.
        mvc.perform(get("/__testes/relogio")).andExpect(status().isNotFound());
        mvc.perform(post("/__testes/relogio/avancar").contentType("application/json").content("{\"segundos\":1800}"))
                .andExpect(status().isNotFound());
    }
    // Intervenção RF0055: valida autorização da página e do JSON sem transformar acesso negado em erro 500.
    @Test void grafico_protegePaginaEConsulta() throws Exception {
        mvc.perform(get("/admin/grafico")).andExpect(status().isForbidden());
        mvc.perform(get("/admin/grafico/dados")).andExpect(status().isForbidden());
        MockHttpSession session = autenticar();
        mvc.perform(get("/admin/grafico").session(session)).andExpect(status().isOk());
        mvc.perform(get("/admin/grafico/dados").session(session)).andExpect(status().isBadRequest());
    }
}
