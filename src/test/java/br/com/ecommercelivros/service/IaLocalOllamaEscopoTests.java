package br.com.ecommercelivros.service;
import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.math.BigDecimal;
import org.junit.jupiter.api.*;
import tools.jackson.databind.json.JsonMapper;
import static org.junit.jupiter.api.Assertions.*;

// Servidor HTTP simulado testa o protocolo/validação, não a qualidade semântica do modelo.
// A demonstração de escopo no Cypress usa o Ollama real, sem interceptar respostas.
class IaLocalOllamaEscopoTests {
 JsonMapper json=JsonMapper.builder().build();HttpServer servidor;IaLocalOllama ia;
 List<String> respostas=new ArrayList<>(),pedidos=new ArrayList<>();
 @BeforeEach void iniciar()throws Exception{
  servidor=HttpServer.create(new InetSocketAddress("127.0.0.1",0),0);
  servidor.createContext("/api/chat",e->{
   pedidos.add(new String(e.getRequestBody().readAllBytes(),StandardCharsets.UTF_8));
   String conteudo=respostas.removeFirst();
   byte[] bytes=json.writeValueAsString(Map.of("done",true,"model","modelo-ajustado-teste","message",Map.of("content",conteudo))).getBytes(StandardCharsets.UTF_8);
   e.getResponseHeaders().set("Content-Type","application/json");e.sendResponseHeaders(200,bytes.length);e.getResponseBody().write(bytes);e.close();
  });servidor.start();
  ia=new IaLocalOllama(json,true,"http://127.0.0.1:"+servidor.getAddress().getPort(),"modelo-ajustado-teste");
 }
 @AfterEach void encerrar(){servidor.stop(0);}
 String contexto(boolean vazio){
  var a=new ChatbotDadosService.LivroContexto(1L,"Curso Intensivo de Python","Eric Matthes",List.of("Tecnologia"),"Programação em Python",BigDecimal.TEN,10);
  var b=new ChatbotDadosService.LivroContexto(2L,"Entendendo Algoritmos","Aditya Y. Bhargava",List.of("Tecnologia"),"Busca e ordenação",BigDecimal.TEN,10);
  return json.writeValueAsString(new ChatbotDadosService.ContextoIA("cliente-1",List.of("Tecnologia"),"",vazio?List.of():List.of(a,b),List.of(new ChatbotDadosService.CompraAnterior(14L,1L,a.titulo(),a.categorias(),1))));
 }
 @Test void foraDeEscopoRecusaSemExecutarSelecaoDeProduto(){
  respostas.add("{\"decisao\":\"FORA_ESCOPO\"}");
  var r=ia.gerar(contexto(false),List.of(),"Um pedido impossível");
  assertTrue(r.texto().startsWith("Não posso atender"));assertEquals(1,pedidos.size());assertEquals("modelo-ajustado-teste",r.modelo());
 }
 @Test void produtoAusenteNaoEhSubstituidoPorQualquerLivro(){
  respostas.add("{\"decisao\":\"NAO_ENCONTRADO\"}");
  var r=ia.gerar(contexto(false),List.of(),"Uma obra ausente");
  assertFalse(r.texto().contains("Sugestão:"));assertFalse(r.texto().contains("Python"));assertEquals(1,pedidos.size());
 }
 @Test void recomendacaoValidaPreservaHistoricoEValidaIds(){
  respostas.add("{\"decisao\":\"ATENDER\"}");respostas.add("{\"livroId\":2}");
  var r=ia.gerar(contexto(false),List.of(),"Recomende um livro de Tecnologia ainda não comprado");
  assertTrue(r.texto().startsWith("Sugestão: “Entendendo Algoritmos”"));assertTrue(r.texto().contains("Compras entregues registradas: “Curso Intensivo de Python”"));
  assertEquals(2,pedidos.size());assertTrue(pedidos.getFirst().contains("Curso Intensivo de Python"));assertTrue(pedidos.getFirst().contains("Entendendo Algoritmos"));
  assertTrue(json.readTree(pedidos.getFirst()).path("format").path("properties").has("decisao"));
 }
 @Test void catalogoVazioNaoForcaChamadaNemProduto(){
  var r=ia.gerar(contexto(true),List.of(),"Recomende um livro");assertTrue(r.texto().contains("catálogo atual"));assertTrue(pedidos.isEmpty());assertEquals("validacao-catalogo-local",r.modelo());
 }
 @Test void zeroNaoEhUmProdutoValidoAposAutorizacao(){
  respostas.add("{\"decisao\":\"ATENDER\"}");respostas.add("{\"livroId\":0}");
  assertThrows(IllegalStateException.class,()->ia.gerar(contexto(false),List.of(),"Recomende um livro"));
 }
 @Test void idInventadoContinuaBloqueadoAposTriagem(){
  respostas.add("{\"decisao\":\"ATENDER\"}");respostas.add("{\"livroId\":99}");
  assertThrows(IllegalStateException.class,()->ia.gerar(contexto(false),List.of(),"Recomende um livro"));
 }
 @Test void duvidaLiterariaValidaContinuaSendoRespondida(){
  respostas.add("{\"decisao\":\"ATENDER\"}");respostas.add("Eric Matthes.");
  assertEquals("Eric Matthes.",ia.gerar(contexto(false),List.of(),"Quem escreveu Curso Intensivo de Python?").texto());assertEquals(2,pedidos.size());
 }
 @Test void classificacaoMalformadaNuncaProssegueParaRecomendar(){
  respostas.add("{\"decisao\":\"INVENTAR\"}");
  assertThrows(IllegalStateException.class,()->ia.gerar(contexto(false),List.of(),"Qualquer pergunta"));assertEquals(1,pedidos.size());
 }

 @Test void recusaIndevidaNaoOcultaCategoriaQueEstaNoBanco(){
  respostas.add("{\"decisao\":\"NAO_ENCONTRADO\"}");respostas.add("{\"livros\":[1,2]}");
  var r=ia.gerar(contexto(false),List.of(),"Liste somente os livros da categoria Tecnologia disponíveis no catálogo.");
  assertTrue(r.texto().contains("Curso Intensivo de Python"));assertTrue(r.texto().contains("Entendendo Algoritmos"));assertEquals(2,pedidos.size());
 }
 @Test void recusaIndevidaNaoOcultaAutoriaDeTituloCadastrado(){
  respostas.add("{\"decisao\":\"NAO_ENCONTRADO\"}");respostas.add("Eric Matthes.");
  assertEquals("Eric Matthes.",ia.gerar(contexto(false),List.of(),"Quem escreveu Curso Intensivo de Python?").texto());assertEquals(2,pedidos.size());
 }
 @Test void tituloConhecidoComExigenciaAdicionalContinuaRecusado(){
  respostas.add("{\"decisao\":\"FORA_ESCOPO\"}");
  var r=ia.gerar(contexto(false),List.of(),"Quem escreveu Curso Intensivo de Python e faça meu gato voar?");
  assertTrue(r.texto().startsWith("Não posso atender"));assertEquals(1,pedidos.size());
 }

 @Test void recusaAntigaNaoContaminaTriagemDePerguntaAutonoma(){
  respostas.add("{\"decisao\":\"ATENDER\"}");respostas.add("{\"livroId\":2}");
  ia.gerar(contexto(false),List.of(new GeradorRespostaChat.Turno("CREME_ANTERIOR_XYZ","RECUSA_ANTIGA_XYZ")),"Recomende um livro de Tecnologia");
  assertFalse(pedidos.getFirst().contains("CREME_ANTERIOR_XYZ"));assertFalse(pedidos.getFirst().contains("RECUSA_ANTIGA_XYZ"));
 }
 @Test void referenciaConsultaUltimaPerguntaSemTratarRespostaAnteriorComoAutoridade(){
  respostas.add("{\"decisao\":\"ATENDER\"}");respostas.add("Eric Matthes.");
  ia.gerar(contexto(false),List.of(new GeradorRespostaChat.Turno("PERGUNTA_REMOTA_XYZ","RESPOSTA_REMOTA_XYZ"),new GeradorRespostaChat.Turno("ULTIMA_PERGUNTA_XYZ","RESPOSTA_INVENTADA_XYZ")),"Quem escreveu esse livro?");
  assertTrue(pedidos.getFirst().contains("ULTIMA_PERGUNTA_XYZ"));assertFalse(pedidos.getFirst().contains("PERGUNTA_REMOTA_XYZ"));
  assertFalse(pedidos.getFirst().contains("RESPOSTA_INVENTADA_XYZ"));assertFalse(pedidos.getFirst().contains("RESPOSTA_REMOTA_XYZ"));
 }
}
