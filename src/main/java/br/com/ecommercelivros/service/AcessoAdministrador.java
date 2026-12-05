package br.com.ecommercelivros.service;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/** Intervenção RF0039/RF0040: autentica o administrador dos novos comandos de entrega.
 * A identidade vem de credenciais configuradas no servidor, nunca de um campo de perfil no navegador. */
@Service
public class AcessoAdministrador {
    private static final String IDENTIDADE = AcessoAdministrador.class.getName() + ".identidade";
    private static final String CSRF = AcessoAdministrador.class.getName() + ".csrf";
    private final ProtecaoDados protecao;
    private final String usuarioConfigurado;
    private final String senhaHash;
    private final SecureRandom random = new SecureRandom();

    public AcessoAdministrador(ProtecaoDados protecao,
                              @Value("${livraria.admin.usuario:}") String usuario,
                              @Value("${livraria.admin.senha-hash:}") String senhaHash) {
        this.protecao = protecao;
        this.usuarioConfigurado = usuario;
        this.senhaHash = senhaHash;
    }

    // Intervenção: somente o objeto criado após autenticação representa o perfil administrativo.
    private record Identidade(String usuario) { }

    public String usuario(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        Object identidade = session == null ? null : session.getAttribute(IDENTIDADE);
        return identidade instanceof Identidade administrador ? administrador.usuario() : null;
    }

    public boolean configurado() {
        return usuarioConfigurado != null && !usuarioConfigurado.isBlank() && usuarioConfigurado.length() <= 255
                && senhaHash != null && senhaHash.startsWith("pbkdf2$");
    }

    // Intervenção: cada sessão recebe um segredo aleatório; senhas e tokens não são auditados nem registrados em log.
    public String token(HttpServletRequest request) {
        HttpSession session = request.getSession();
        synchronized (session) {
            Object existente = session.getAttribute(CSRF);
            if (existente instanceof String segredo) return segredo;
            String segredo = novoToken();
            session.setAttribute(CSRF, segredo);
            return segredo;
        }
    }

    public boolean tokenValido(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        Object esperado = session == null ? null : session.getAttribute(CSRF);
        String recebido = request.getParameter("_csrf");
        return esperado instanceof String segredo && recebido != null
                && MessageDigest.isEqual(segredo.getBytes(StandardCharsets.UTF_8), recebido.getBytes(StandardCharsets.UTF_8));
    }

    // Intervenção: gira sessão e CSRF após o login, preservando apenas o contexto de compra já mantido pelo servidor.
    public boolean autenticar(String usuario, String senha, HttpServletRequest request) {
        // Intervenção: limita a entrada técnica antes do PBKDF2 e mantém o login compatível com o campo de auditoria.
        if (!configurado() || usuario == null || senha == null || usuario.length() > 255 || senha.length() > 1024) return false;
        boolean senhaCorreta = protecao.confere(senha, senhaHash);
        if (!usuarioConfigurado.equals(usuario) || !senhaCorreta) return false;
        HttpSession session = request.getSession();
        request.changeSessionId();
        session.setAttribute(IDENTIDADE, new Identidade(usuarioConfigurado));
        session.setAttribute(CSRF, novoToken());
        return true;
    }

    // Intervenção: logout invalida a identidade e o token da sessão anterior.
    public void sair(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
    }

    private String novoToken() {
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    /** Intervenção: falhas de autorização têm tratamento próprio, sem se confundirem com regras do pedido. */
    public static class AcessoNegado extends RuntimeException {
        public AcessoNegado(String mensagem) { super(mensagem); }
    }
}
