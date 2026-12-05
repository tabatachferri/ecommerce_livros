package br.com.ecommercelivros;
import br.com.ecommercelivros.controller.CatalogoChatController;
import br.com.ecommercelivros.service.*;
import br.com.ecommercelivros.model.MensagemChat;
import org.junit.jupiter.api.*;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.web.server.ResponseStatusException;
import java.util.*;
import static org.mockito.Mockito.*;
import static org.junit.jupiter.api.Assertions.*;

// Contratos do painel: conversa pública não consulta histórico privado e avaliação preserva autoria.
class CatalogoChatTests {
 AcessoClienteChat acesso=mock(AcessoClienteChat.class);
 ChatbotDadosService dados=mock(ChatbotDadosService.class);
 ChatbotService chat=mock(ChatbotService.class);
 GeradorRespostaChat ia=mock(GeradorRespostaChat.class);
 CatalogoChatController c=new CatalogoChatController(acesso,dados,chat,ia);
 MockHttpSession s=new MockHttpSession();
 @BeforeEach void visitante(){when(acesso.id(s)).thenReturn(null);}
 String csrf(){return c.estado(s).get("csrf").toString();}
 @Test void visitanteConversaSemCriarClienteOuConsultarCompras(){
  String token=csrf();when(dados.contextoVisitante()).thenReturn("catalogo-publico");
  when(ia.gerar(eq("catalogo-publico"),anyList(),eq("Indique um livro"))).thenReturn(new GeradorRespostaChat.Resposta("Uma indicação","modelo-ajustado"));
  var m=c.mensagem(token,new CatalogoChatController.Pergunta("Indique um livro"),s);
  assertNull(m.id());assertEquals("Uma indicação",m.resposta());
  verify(dados,never()).pagina(anyLong());verify(dados,never()).preparar(anyLong());verifyNoInteractions(chat);
 }
 @Test void csrfAusenteBloqueiaGeracao(){
  assertThrows(ResponseStatusException.class,()->c.mensagem(null,new CatalogoChatController.Pergunta("Olá"),s));verifyNoInteractions(ia,chat);
 }
 @Test void perguntaVaziaNaoChamaModelo(){
  String token=csrf();assertThrows(IllegalArgumentException.class,()->c.mensagem(token,new CatalogoChatController.Pergunta("  "),s));verifyNoInteractions(ia,chat);
 }
 @Test void clienteRecebeExatamenteMensagemRegistradaNestaChamada(){
  String token=csrf();when(acesso.id(s)).thenReturn(7L);
  var m=new MensagemChat();m.setPergunta("Recomende");m.setResposta("Sua recomendação");m.setModelo("ajustado");
  when(chat.responder(7L,"Recomende")).thenReturn(m);
  assertEquals("Sua recomendação",c.mensagem(token,new CatalogoChatController.Pergunta("Recomende"),s).resposta());verifyNoInteractions(ia);
 }
 @Test void visitanteNaoRegistraFeedbackDeOutroCliente(){
  String token=csrf();assertThrows(ResponseStatusException.class,()->c.feedback(token,new CatalogoChatController.Avaliacao(8L,true,""),s));verify(dados,never()).avaliar(anyLong(),anyLong(),anyBoolean(),anyString());
 }
 @Test void feedbackUsaClienteDaSessao(){
  String token=csrf();when(acesso.id(s)).thenReturn(7L);
  c.feedback(token,new CatalogoChatController.Avaliacao(8L,false,"Correção"),s);
  verify(dados).avaliar(7L,8L,false,"Correção");
 }
}

