// Fixtures de resposta são exclusivas dos testes de interface; não são treinamento ou evidência de geração real.
describe('Painel de leitura no catálogo',()=>{
 before(()=>{
  // Livro sintético criado pela interface exclusivamente na base H2 isolada.
  cy.visit('/admin/livros');
  const campos={titulo:'Livro de teste de interface',autor:'Autor de teste',categorias:'Literatura',ano:'2026',editora:'Editora de teste',edicao:'1',isbn:String(Date.now()),paginas:'120',sinopse:'Exemplar sintético para verificar a apresentação do catálogo.',altura:'20',largura:'15',profundidade:'2',peso:'0.5',codigoBarras:String(Date.now())};
  for(const [nome,valor] of Object.entries(campos))cy.get(`[name="${nome}"]`).type(valor,{delay:0});
  cy.get('[name="grupo"]').select('Padrao');cy.get('[data-cy="salvar-livro"]').click();
  cy.get('[name="livroId"] option').contains('Livro de teste de interface').invoke('val').then(id=>{cy.get('[name="livroId"]').select(id);});
  cy.get('[name="quantidade"]').type('20');cy.get('[name="custo"]').type('20');cy.get('[name="fornecedor"]').select('Distribuidora HF');cy.get('[data-cy="salvar-estoque"]').click();
 });
 it('abre sem login e conversa sem navegar nem executar HTML da resposta',()=>{
  cy.intercept('POST','/catalogo-chat/mensagem',{statusCode:200,body:{id:null,resposta:'Procure um livro de Tecnologia. <script>window.injetado=true</script>',modelo:'fixture-interface'}}).as('responder');
  cy.visit('/livros');cy.get('#hf-chat-launch').click();cy.get('#hf-chat-identity').should('contain','sem cadastro');
  cy.get('#hf-chat-question').type('Que livro posso ler?');cy.get('#hf-chat-form').submit();cy.wait('@responder');
  cy.get('.hf-assistant').last().should('contain','Procure um livro');cy.window().its('injetado').should('not.exist');cy.location('pathname').should('eq','/livros');
  cy.get('.hf-votes').should('not.exist');cy.screenshot('catalogo-chat-desktop',{capture:'viewport'});
  cy.get('#hf-chat-close').click();cy.get('#hf-chat').should('not.be.visible');
 });
 it('filtra catálogo e informa ausência de resultados',()=>{
  cy.visit('/livros');cy.get('#hf-search').type('titulo-inexistente-xyz');cy.get('#hf-empty').should('be.visible');cy.get('[data-cy=livro]').filter(':visible').should('have.length',0);
  cy.get('#hf-search').clear();cy.get('[data-cy=livro]:visible').should('have.length.greaterThan',0);
 });
 it('mostra falha da IA sem perder a pergunta e permite nova tentativa',()=>{
  cy.intercept('POST','/catalogo-chat/mensagem',{statusCode:400,body:{mensagem:'Assistente indisponível neste teste.'}});
  cy.visit('/livros');cy.get('#hf-chat-launch').click();cy.get('#hf-chat-identity').should('contain','sem cadastro');
  cy.get('#hf-chat-question').type('Quero uma indicação');cy.get('#hf-chat-form').submit();
  cy.get('#hf-chat-status').should('contain','indisponível');cy.get('#hf-chat-question').should('have.value','Quero uma indicação');cy.get('#hf-chat-send').should('not.be.disabled');
 });
 it('painel cabe na tela do celular e fecha com Escape',()=>{
  cy.viewport(390,650);cy.visit('/livros');cy.get('#hf-chat-launch').click();cy.get('#hf-chat-identity').should('contain','sem cadastro');
  cy.get('#hf-chat').then(el=>{const box=el[0].getBoundingClientRect();expect(box.left).to.be.at.least(0);expect(box.right).to.be.at.most(390);expect(box.top).to.be.at.least(0);});
  cy.screenshot('catalogo-chat-celular',{capture:'viewport'});cy.get('#hf-chat-question').type('{esc}');cy.get('#hf-chat').should('not.be.visible');
 });
 it('API pública responde e rejeita mensagens sem CSRF',()=>{
  cy.request('/catalogo-chat').then(r=>{expect(r.body.autenticado).to.eq(false);expect(r.body.csrf).to.be.a('string');});
  cy.request({method:'POST',url:'/catalogo-chat/mensagem',body:{pergunta:'Olá'},failOnStatusCode:false}).its('status').should('eq',403);
 });
});

