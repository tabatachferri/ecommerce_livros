// RNF0044: perguntas são enviadas à IA em execução; nenhum intercept altera a resposta do modelo.
const ana='ana.chatbot@livraria.example',bruno='bruno.chatbot@livraria.example';
let configuracaoChat;
function entrar(email=ana){
 // Entrega final: usa a credencial acadêmica configurada para a cópia restaurada, sem exibi-la no log.
 cy.visit('/chatbot/acesso');cy.get('[name=email]').type(email);cy.get('[name=senha]').type(configuracaoChat.chatbotSenha,{log:false});
 // Navegação: o cliente entra no catálogo e abre o chatbot pelo menu real.
 cy.get('[data-cy=login-chat]').submit();cy.location('pathname').should('eq','/livros');cy.get('[data-cy=abrir-chatbot]').click();
 // O menu abre o painel integrado; a área pessoal é acessada pelo link real do painel.
 cy.get('#hf-chat').should('be.visible');cy.get('#hf-chat a[href="/chatbot"]').click();
 cy.location('pathname').should('eq','/chatbot');
}
function perguntar(texto){
 cy.get('[data-cy=pergunta-chat] [name=pergunta]').type(texto);
 cy.get('[data-cy=pergunta-chat]').submit();cy.get('[data-cy=erro-chat]').should('not.exist');
 return cy.get('[data-cy=interacao-chat]').last();
}
describe('RNF0044 — chatbot com IA generativa e PostgreSQL',()=>{
 // Cypress 16 removeu Cypress.env(): lê somente as chaves necessárias pela API assíncrona, sem logar valores.
 before(()=>cy.env(['chatbotSenha','chatbotBanco','chatbotModelo'],{log:false}).then(valores=>{configuracaoChat=valores;}));
 it('1. Confere massa real e registra o modelo ajustado usado na geração',()=>{
  // Entrega final: a consulta SQL deve usar o destino escolhido, não a base pessoal antiga.
  cy.task('chatbot:ambiente').then(a=>{expect(a.banco).eq(configuracaoChat.chatbotBanco);expect(a.livros).gte(8);expect(a.clientesComCompras).gte(2);});
  entrar();perguntar('Qual é o autor de Entendendo Algoritmos?').then($a=>{
   cy.wrap($a).find('[data-cy=resposta-chat]').invoke('text').should('match',/Bhargava/i);
   // Confere a versão treinada configurada, sem aceitar qualquer modelo com prefixo parecido.
   cy.task('chatbot:mensagem',Number($a.attr('data-id'))).its('modelo').then(m=>{
    expect(m.replace(/:latest$/,'')).eq(configuracaoChat.chatbotModelo.replace(/:latest$/,''));
   });
  });
 });
 it('2. Personaliza usando preferências e reconhece a compra de Ana',()=>{
  entrar();cy.get('[data-cy=preferencias-chat] [type=checkbox]').uncheck();
  cy.get('[data-cy=preferencias-chat] [value="Tecnologia"]').check();
  cy.get('[name=interesses]').clear().type('Quero aprender programação e algoritmos.');cy.get('[data-cy=preferencias-chat]').submit();
  cy.contains('summary','Histórico de compras').click();cy.get('[data-cy=historico-chat]').should('contain','Curso Intensivo de Python');
  perguntar('Considerando minhas compras entregues e minha preferência por Tecnologia, recomende um livro do catálogo que eu ainda não comprei para aprender algoritmos. Informe também qual livro eu já tenho.').find('[data-cy=resposta-chat]').invoke('text').then(t=>{
   // RNF0044: a recomendação e a compra reconhecida precisam corresponder aos fatos de Ana.
   expect(t).match(/Entendendo Algoritmos/i);expect(t).match(/Curso Intensivo de Python/i);expect(t).not.match(/revolução dos bichos|\b1984\b|Sapiens/i);
   // Citar um livro como NÃO comprado é válido; rejeita a atribuição falsa de compra a Fundamentos.
   expect(t).not.match(/(?:já possui|já comprou|já tem|possui a obra)[^.;\n]*Fundamentos de Tecnologia/i);
  });
 });
 it('3. Produz recomendação diferente para Bruno com histórico de Literatura',()=>{
  entrar(bruno);cy.get('[data-cy=preferencias-chat] [type=checkbox]').uncheck();cy.get('[value="Literatura"]').check();
  cy.get('[name=interesses]').clear().type('Gosto de literatura e críticas ao poder.');cy.get('[data-cy=preferencias-chat]').submit();
  cy.contains('summary','Histórico de compras').click();cy.get('[data-cy=historico-chat]').should('contain','1984');
  perguntar('Recomende um livro de Literatura que eu ainda não comprei. Considere minhas compras entregues.').find('[data-cy=resposta-chat]').invoke('text').then(t=>{
   expect(t).match(/Sugestão:[\s\S]*revolução dos bichos/i);expect(t).match(/Compras entregues registradas:[\s\S]*1984/i);expect(t).not.match(/Curso Intensivo de Python|Entendendo Algoritmos|Fundamentos de Tecnologia|Sapiens/i);
  });
 });
 it('4. Ajuda a buscar livros de uma categoria sem misturar outras',()=>{
  entrar();perguntar('Liste somente os livros da categoria Tecnologia disponíveis no catálogo.').find('[data-cy=resposta-chat]').invoke('text').then(t=>{
   expect(t).match(/Python/i);expect(t).match(/Algoritmos/i);expect(t).not.match(/Sapiens|revolução dos bichos|Horizontes da Literatura|Percursos da História|\b1984\b/i);
  });
 });
 it('5. Responde dúvida livre sobre o tema de um livro',()=>{
  entrar(bruno);perguntar('Qual é o tema do livro 1984, de George Orwell? Sem spoilers.').find('[data-cy=resposta-chat]').invoke('text').should('match',/vigilância|totalitar|controle|liberdade/i);
 });
 it('6. Sugere conteúdo relevante no próprio chat',()=>{
  entrar();perguntar('Que temas devo estudar para compreender algoritmos? Sugira uma sequência curta de leitura e estudo.').find('[data-cy=resposta-chat]').invoke('text').should('match',/busca|ordenação|recursão|estrutura|complexidade|grafo|hash|eficiência|árvor/i);
 });
 it('7. Persiste avaliações útil e não útil na mesma resposta',()=>{
  entrar();perguntar('Quem escreveu Curso Intensivo de Python?').then($a=>{
   // O voto útil só é registrado depois de conferir o fato bibliográfico da resposta real.
   cy.wrap($a).find('[data-cy=resposta-chat]').invoke('text').should('match',/Eric Matthes/i);
   const id=Number($a.attr('data-id'));
   cy.wrap($a).find('[value=true]').check();cy.wrap($a).find('[data-cy=feedback-chat]').submit();
   cy.task('chatbot:feedback',id).should('deep.equal',{quantidade:1,util:true});
   cy.get(`[data-id="${id}"] [value=false]`).check();
   cy.get(`[data-id="${id}"] [name=correcao]`).type('Avaliação técnica automatizada para demonstrar revisão; não representa aprovação humana da resposta.');
   cy.get(`[data-id="${id}"] [data-cy=feedback-chat]`).submit();
   cy.task('chatbot:feedback',id).should('deep.equal',{quantidade:1,util:false});
  });
 });
 // Não presume que mensagem #1 pertença a outro cliente: cria e identifica o registro do Bruno.
 it('8. Protege a área pessoal e impede alteração de feedback de outro cliente',()=>{
  cy.visit('/chatbot');cy.location('pathname').should('eq','/chatbot/acesso');
  cy.request({method:'POST',url:'/chatbot/mensagem',body:{pergunta:'Olá'},form:true,failOnStatusCode:false}).its('status').should('eq',401);
  entrar(bruno);perguntar('Quem escreveu 1984?').then($a=>{
   const idBruno=Number($a.attr('data-id'));
   cy.wrap($a).find('[data-cy=resposta-chat]').invoke('text').should('match',/George Orwell/i);
   entrar(ana);cy.get('[name=_csrf]').first().invoke('val').then(token=>{
    cy.request({method:'POST',url:'/chatbot/feedback',form:true,body:{_csrf:token,mensagemId:idBruno,util:true},followRedirect:false,failOnStatusCode:false}).its('status').should('eq',302);
    cy.visit('/chatbot');cy.get('[data-cy=erro-chat]').should('contain','não pertence');
    cy.task('chatbot:feedback',idBruno).its('quantidade').should('eq',0);
   });
  });
 });
});
