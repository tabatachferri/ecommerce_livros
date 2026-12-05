// Ensaio contínuo pela interface. Não usa SQL para fabricar pedidos, pagamentos ou trocas.
describe('Entrega final — ensaio completo da compra e troca',()=>{
 const marca=Date.now();let cliente,livros=[],pedido,cupom,credito;
 const cartoes=['4111111111111111','5555555555554444','4012888888881881'];
 function registrar(etapa,detalhe){cy.task('roteiro:registrar',{etapa,detalhe});}
 function selecionarEndereco(){cy.get('[data-cy=endereco-perfil] select option').eq(1).invoke('val').then(id=>cy.get('[data-cy=endereco-perfil] select').select(id));cy.get('[data-cy=endereco-perfil] button').click();}
 function pagar(i,v){cy.get('[data-cy=cartao-perfil] select option').eq(i+1).invoke('val').then(id=>cy.get('[data-cy=cartao-perfil] select').select(id));cy.get('[data-cy=cartao-perfil] [name=valor]').clear().type(Number(v).toFixed(2));cy.get('[data-cy=cartao-perfil] button').click();}
 // Conta sintética do cluster isolado, igual à usada nas suítes existentes; não é senha pessoal da usuária.
 function admin(){cy.clearCookies();cy.visit('/admin/acesso');cy.get('[name=usuario]').type('admin.hf');cy.get('[name=senha]').type('Entrega@2026',{log:false});cy.get('[data-cy=entrar-admin]').click();}
 // Alterna o perfil pela autenticação real, sem misturar sessões de cliente e administrador.
 function entrarCliente(){cy.clearCookies();cy.visit('/chatbot/acesso');cy.then(()=>{cy.get('[name=email]').type(cliente.email);cy.get('[name=senha]').type(cliente.senha,{log:false});});cy.get('[data-cy=login-chat]').submit();cy.location('pathname').should('eq','/livros');}
 function acao(botao,status){cy.visit('/admin/pedidos');cy.get(`[data-cy=pedido-admin][data-id="${pedido}"] [data-cy=${botao}]`).click();cy.get(`[data-cy=pedido-admin][data-id="${pedido}"] [data-cy=status-validacao]`).should('have.text',status);registrar('status',{pedido,status});}
 it('cadastro → endereço → cinco produtos → recusa de R$9 → três cartões + cupom → entrega → troca parcial → recompra',()=>{
  cy.visit('/livros');
  // Usa o catálogo existente da gravação; cinco itens com saldo suficiente são pré-condição explícita.
  cy.get('[data-cy=livro]').then(cards=>{
   const titulos=['Entendendo Algoritmos','A revolução dos bichos','Sapiens (Nova edição)','Curso Intensivo de Python','1984'];
   livros=titulos.map(titulo=>{const c=[...cards].find(e=>e.querySelector('h2').textContent.trim()===titulo);expect(c,titulo).to.exist;expect(Number(c.querySelector('[data-cy=disponivel]').textContent)).gte(4);return {id:c.dataset.id,titulo,preco:Number(c.querySelector('[data-cy=preco]').textContent),estoque:Number(c.querySelector('[data-cy=estoque]').textContent)};});
   expect(livros,'cinco livros com saldo suficiente').length(5);
  });
  cy.dadosCliente().then(d=>{cliente=d;cy.visit('/cadastro');cy.preencherCliente(d);cy.get('[data-cy=salvar]').click();cy.location('pathname').should('eq','/livros');
   cy.visit('/clientes');cy.contains('[data-cy=cliente]',d.nome).invoke('attr','data-id').then(id=>{
    cliente.id=Number(id);cy.visit(`/clientes/${id}/enderecos`);cy.get('[data-cy=editar-endereco]').first().click();cy.get('[name=logradouro]').clear().type(`Rua Ensaio Video ${marca}`);cy.get('[data-cy=salvar]').click();cy.get('[data-cy=endereco]').should('contain',`Rua Ensaio Video ${marca}`);
    cartoes.forEach((n,i)=>{cy.visit(`/clientes/${id}/cartoes`);cy.get('[name=numero]').type(n,{log:false});cy.get('[name=nomeImpresso]').type('Ensaio acadêmico');cy.get('[name=bandeira]').select(i===1?'Mastercard':'Visa');cy.get('[name=codigoSeguranca]').type('123',{log:false});cy.get('[data-cy=salvar]').click();cy.get('[data-cy=sucesso]').should('contain','Cartão cadastrado');});
   });
  });
  cy.visit('/chatbot/acesso');cy.then(()=>{cy.get('[name=email]').type(cliente.email);cy.get('[name=senha]').type(cliente.senha,{log:false});});cy.get('[data-cy=login-chat]').submit();cy.location('pathname').should('eq','/livros');
  cy.then(()=>{registrar('cadastro',{clienteId:cliente.id,email:cliente.email,enderecoAlterado:true,cartoes:3});});
  cy.get('[data-cy=nova-compra-autenticada] button').click();
  for(let i=0;i<5;i++)cy.then(()=>{cy.get(`[data-cy=livro][data-id="${livros[i].id}"]`).within(()=>{cy.get('[name=quantidade]').clear().type(String([4,2,1,1,1][i]));cy.get('[data-cy=adicionar]').click();});cy.visit('/livros');});
  cy.visit('/carrinho');cy.get('[data-cy=iniciar-compra]').click();selecionarEndereco();
  cy.get('[data-cy=subtotal]').invoke('text').then(t=>expect(Number(t)).closeTo(livros.reduce((s,l,i)=>s+l.preco*[4,2,1,1,1][i],0),0.001));
  // O PDF permite cupom inicial previamente cadastrado. A segunda compra usa o cupom realmente emitido pela troca.
  cy.get('[data-cy=cupom-disponivel]').then(c=>{const escolhido=[...c].find(e=>e.dataset.codigo.startsWith('DEMO-T20-'));expect(escolhido,'cupom inicial livre de R$20').to.exist;cy.get('[data-cy=cupons-form] input').type(escolhido.dataset.codigo);});cy.get('[data-cy=cupons-form] button').click();
  cy.get('[data-cy=valor-cupons]').should('have.text','20.00');
  cy.get('[data-cy=restante]').invoke('text').then(t=>{let saldo=Number(t);expect(saldo).greaterThan(30);pagar(0,9);pagar(1,10);pagar(2,saldo-19);});
  cy.get('[data-cy=finalizar]').click();cy.location('pathname').should('eq','/checkout');cy.get('[data-cy=erro-compra]').should('contain','Cada cartão deve pagar ao menos R$ 10,00');registrar('recusa_cartao_9','Checkout preservado, pedido não finalizado.');
  for(let i=0;i<3;i++)cy.get('[data-cy=pagamento] button').first().click();
  cy.get('[data-cy=restante]').invoke('text').then(t=>{pagar(0,10);pagar(1,10);pagar(2,Number(t)-20);});cy.get('[data-cy=pagamento]').should('have.length',3);
  // Regressão: atrasa apenas a resposta HTTP real, mantendo o pedido persistido e sem simular pagamento.
  // A confirmação deve prevalecer sobre o polling de reserva a cada dois segundos.
  cy.intercept('POST','/checkout/finalizar',req=>req.continue(res=>res.setDelay(2500))).as('confirmacaoReal');
  cy.get('[data-cy=finalizar]').click();cy.get('[data-cy=pedido-id]').invoke('text').then(id=>{pedido=Number(id.trim());registrar('pedido_criado',{pedido,clienteId:cliente.id,itens:livros.map((l,i)=>({...l,quantidade:[4,2,1,1,1][i]})),cartoes:3,cupomInicial:20});});
  admin();cy.then(()=>acao('validar-pagamento','APROVADA'));cy.then(()=>acao('despachar-pedido','EM TRANSPORTE'));cy.then(()=>acao('confirmar-entrega','ENTREGUE'));
  entrarCliente();
  cy.then(()=>{cy.visit(`/troca?pedidoId=${pedido}`);cy.get(`[data-cy=item-troca][data-livro="${livros[0].id}"] input`).clear().type('1');});cy.get('[data-cy=confirmar-solicitacao-troca]').click();
  admin();cy.visit('/admin/trocas');cy.then(()=>{cy.get(`[data-cy=troca-admin][data-pedido="${pedido}"] [data-cy=troca-quantidade]`).should('have.text','1');cy.get(`[data-cy=troca-admin][data-pedido="${pedido}"] [data-cy=autorizar-troca]`).click();});
  cy.then(()=>{cy.get(`[data-cy=troca-admin][data-pedido="${pedido}"] [name=retornarEstoque]`).select('true');cy.get(`[data-cy=troca-admin][data-pedido="${pedido}"] [data-cy=receber-troca]`).click();});
  cy.then(()=>{cy.get(`[data-cy=troca-admin][data-pedido="${pedido}"] [data-cy=cupom-troca]`).invoke('text').then(c=>cupom=c.trim());cy.get(`[data-cy=troca-admin][data-pedido="${pedido}"] [data-cy=valor-cupom-troca]`).invoke('text').then(v=>{credito=Number(v);expect(credito).eq(livros[0].preco);});});
  entrarCliente();cy.visit('/minhas-compras');cy.then(()=>cy.contains(cupom).should('exist'));
  cy.visit('/livros');cy.then(()=>livros.forEach((l,i)=>cy.get(`[data-cy=livro][data-id="${l.id}"] [data-cy=estoque]`).invoke('text').then(v=>expect(Number(v)).eq(l.estoque-[4,2,1,1,1][i]+(i===0?1:0)))));
  cy.get('[data-cy=nova-compra-autenticada] button').click();cy.then(()=>{cy.get(`[data-cy=livro][data-id="${livros[3].id}"] [data-cy=adicionar]`).click();});cy.get('[data-cy=iniciar-compra]').click();selecionarEndereco();
  cy.then(()=>cy.get('[data-cy=cupons-form] input').type(cupom));cy.get('[data-cy=cupons-form] button').click();cy.get('[data-cy=valor-cupons]').invoke('text').then(v=>expect(Number(v)).eq(credito));
  cy.get('[data-cy=restante]').invoke('text').then(t=>{expect(Number(t),'diferença positiva paga no cartão').greaterThan(0);registrar('saldo_recompra',{saldo:Number(t),credito});pagar(0,Number(t));});cy.get('[data-cy=pagamento]').should('have.length',1);cy.get('[data-cy=finalizar]').click();
  cy.get('[data-cy=pedido-id]').invoke('text').then(id=>{let origem=pedido;pedido=Number(id.trim());registrar('recompra',{pedido,origem,cupom,credito,unidadesTrocadas:1});});admin();cy.then(()=>acao('validar-pagamento','APROVADA'));
  cy.screenshot('roteiro-video-concluido',{capture:'viewport'});
 });
});
