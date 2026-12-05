package br.com.ecommercelivros.service;
import java.security.SecureRandom;
import java.security.MessageDigest;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import javax.crypto.Cipher;
import javax.crypto.spec.SecretKeySpec;
import javax.crypto.spec.GCMParameterSpec;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/** RNF0033: hash PBKDF2 com salt aleatório; números de cartão protegidos com AES-GCM. */
@Component
public class ProtecaoDados {
    private final SecureRandom random = new SecureRandom();
    private final byte[] chave;

    // Intervenção: exige configuração estável para que cartões continuem legíveis após reinício.
    public ProtecaoDados(@Value("${livraria.cartoes.chave}") String chave) {
        this.chave = Base64.getDecoder().decode(chave);
        if (this.chave.length != 32) throw new IllegalArgumentException("Chave de cartões deve ter 32 bytes.");
    }

    public String hash(String senha) {
        byte[] salt = new byte[16];
        random.nextBytes(salt);
        return "pbkdf2$210000$" + Base64.getEncoder().encodeToString(salt) + "$" + derivar(senha, salt, 210000);
    }

    // Intervenção: comparação constante evita comparar a senha com texto armazenado.
    public boolean confere(String senha, String hash) {
        if (hash == null || !hash.startsWith("pbkdf2$")) return false;
        try {
            String[] partes = hash.split("\\$");
            String calculado = derivar(senha, Base64.getDecoder().decode(partes[2]), Integer.parseInt(partes[1]));
            return MessageDigest.isEqual(calculado.getBytes(java.nio.charset.StandardCharsets.UTF_8), partes[3].getBytes(java.nio.charset.StandardCharsets.UTF_8));
        } catch (RuntimeException ex) { return false; }
    }

    private String derivar(String senha, byte[] salt, int iteracoes) {
        PBEKeySpec spec = new PBEKeySpec(senha.toCharArray(), salt, iteracoes, 256);
        try {
            return Base64.getEncoder().encodeToString(SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded());
        } catch (java.security.GeneralSecurityException ex) { throw new IllegalStateException("Falha ao proteger senha.", ex); }
        finally { spec.clearPassword(); }
    }

    // Intervenção: cada cartão recebe IV próprio; CVV não é recebido nem armazenado aqui.
    public String protegerCartao(String numero) {
        try {
            byte[] iv = new byte[12]; random.nextBytes(iv);
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.ENCRYPT_MODE, new SecretKeySpec(chave, "AES"), new GCMParameterSpec(128, iv));
            return Base64.getEncoder().encodeToString(iv) + ":" + Base64.getEncoder().encodeToString(cipher.doFinal(numero.getBytes(java.nio.charset.StandardCharsets.UTF_8)));
        } catch (java.security.GeneralSecurityException ex) { throw new IllegalStateException("Falha ao proteger cartão.", ex); }
    }

    // Intervenção RN0037: leitura interna pelo adaptador da operadora; nunca expor o resultado em telas ou logs.
    public String lerCartao(String protegido) {
        try {
            String[] partes = protegido.split(":", -1);
            if (partes.length != 2) throw new IllegalArgumentException("Cartão protegido inválido.");
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE, new SecretKeySpec(chave, "AES"),
                new GCMParameterSpec(128, Base64.getDecoder().decode(partes[0])));
            return new String(cipher.doFinal(Base64.getDecoder().decode(partes[1])), java.nio.charset.StandardCharsets.UTF_8);
        } catch (java.security.GeneralSecurityException | IllegalArgumentException ex) {
            throw new IllegalStateException("Não foi possível ler o cartão para validação.");
        }
    }
}
