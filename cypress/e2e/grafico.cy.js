// Intervenção RF0055/RNF0043/RNF0011: apresenta somente a análise gráfica e usa o PostgreSQL real, sem interceptar respostas fictícias.
describe('Histórico de vendas por categoria — PostgreSQL',()=>{
 const periodo={inicio:'2026-01-01',fim:'2026-03-31'};
 function login(){cy.visit('/admin/acesso');cy.get('[name=usuario]').type('admin.hf');cy.get('[name=senha]').type('Entrega@2026',{log:false});cy.get('[data-cy=entrar-admin]').click();cy.location('pathname').should('eq','/admin/pedidos');}
 function filtros(categorias=['Literatura'],inicio=periodo.inicio,fim=periodo.fim){
  cy.get('[name=inicio]').clear().type(inicio);cy.get('[name=fim]').clear().type(fim);
  cy.get('[name=categorias]').uncheck();categorias.forEach(c=>cy.get('[name=categorias]').filter((i,e)=>e.value===c).check());
 }
 function consultar(){cy.intercept('GET','/admin/grafico/dados*').as('consulta');cy.get('[data-cy=consultar-historico]').click();cy.wait('@consulta').its('response.statusCode').should('eq',200);cy.get('[data-cy=resultado-historico]').should('be.visible');}
 function valor(mes,categoria,total){cy.get(`[data-mes="${mes}"] [data-categoria="${categoria}"]`).should('have.attr','data-valor',String(total));}
 before(()=>{cy.task('grafico:ambiente').then(a=>{expect(a.banco).eq('livraria_grafico_e2e');expect(a.sgbd).contain('PostgreSQL');expect(a.pedidos).eq(12);cy.writeFile('output/testes/grafico/ambiente.json',a);});});
 beforeEach(()=>{login();cy.visit('/admin/grafico');});
 it('RF0055 cenário 1: uma categoria coincide com a soma SQL das vendas ENTREGUE',()=>{
  filtros();consultar();valor('01/2026','Literatura',36);valor('02/2026','Literatura',48);valor('03/2026','Literatura',0);
  cy.task('grafico:oracle').then(rows=>rows.filter(r=>r.categoria==='Literatura').forEach(r=>valor(r.mes,r.categoria,Number(r.valor))));
  // Intervenção RNF0011: registra a primeira consulta antes da asserção, inclusive quando há falha de desempenho.
  cy.get('[data-cy=resultado-historico]').then(elemento=>{
   const d=elemento[0].dataset;
   const medicao={totalMs:Number(d.tempoMs),httpMs:Number(d.tempoHttpMs),leituraMs:Number(d.tempoLeituraMs),desenhoMs:Number(d.tempoDesenhoMs),servidor:d.tempoServidor,limiteMs:1000};
   cy.writeFile('output/testes/grafico/primeira-consulta.json',medicao).then(()=>expect(medicao.totalMs,'primeira consulta com gráfico em ms').at.most(1000));
  });
 });
 it('RF0055 cenário 2: compara três categorias e preenche meses sem vendas com zero',()=>{
  filtros(['Literatura','Tecnologia','História']);consultar();valor('01/2026','Tecnologia',36);valor('02/2026','Tecnologia',0);valor('03/2026','Tecnologia',54);valor('03/2026','História',48);
  cy.task('grafico:oracle').then(rows=>rows.forEach(r=>valor(r.mes,r.categoria,Number(r.valor))));
 });
 it('RNF0043 cenário 3: gráfico de linhas com eixos mês/ano e reais e legenda de cores distintas',()=>{
  filtros(['Literatura','Tecnologia']);consultar();
  cy.get('[data-cy=grafico-linhas] polyline').should('have.length',2).then(lines=>{expect(lines[0].getAttribute('stroke')).not.eq(lines[1].getAttribute('stroke'));expect(lines[0].getAttribute('points').split(' ')).have.length(3);});
  cy.get('[data-cy=grafico-linhas]').should('contain','Mês/ano').and('contain','Vendas (R$)').and('contain','01/2026').and('contain','03/2026');
  cy.get('[data-cy=legenda-historico]').should('contain','Literatura').and('contain','Tecnologia');
  cy.get('[data-cy=tabela-historico]').invoke('text').should('match',/R\$\s*36,00/);
  // Intervenção RNF0045/RNF0046: comprova posição inferior da legenda e tooltip com valor do ponto.
  cy.get('[data-cy=grafico-linhas]').then(svg=>cy.get('[data-cy=legenda-historico]').then(legenda=>expect(svg[0].compareDocumentPosition(legenda[0]) & 4).eq(4)));
  // Intervenção: fevereiro tem ponto exclusivo de Literatura; janeiro sobrepõe duas vendas iguais sem deslocar os valores reais.
  cy.get('[data-ponto-categoria="Literatura"]').eq(1).trigger('mouseenter');
  cy.get('#valor-ponto-historico').should('be.visible').and('contain','Literatura').and('contain','02/2026').invoke('text').should('match',/R\$\s*48,00/);
  // Captura a área visível para evitar erro de composição de página longa no Electron.
    cy.screenshot('RNF0043-comparacao-linhas', { capture: 'viewport' });
 });
 it('RF0055 cenário 4: alterar início e fim atualiza o resultado sem valores antigos',()=>{
  filtros();consultar();filtros(['Literatura'],'2026-02-01','2026-02-28');consultar();cy.get('[data-mes]').should('have.length',1);valor('02/2026','Literatura',48);
  filtros(['Literatura'],'2026-01-01','2026-01-31');consultar();valor('01/2026','Literatura',36);cy.get('[data-mes="02/2026"]').should('not.exist');
 });
 it('RF0055 cenário 5: EM PROCESSAMENTO APROVADA REPROVADA e EM TRANSPORTE não contam',()=>{
  filtros(['Literatura','Tecnologia'],'2026-02-01','2026-03-31');consultar();valor('02/2026','Literatura',48);valor('02/2026','Tecnologia',0);valor('03/2026','Literatura',0);
 });
 it('RF0055 cenário 6: confirmação real da entrega aparece na consulta seguinte',()=>{
  filtros(['Literatura'],'2026-01-01','2026-12-31');consultar();valor('03/2026','Literatura',0);
  cy.visit('/admin/pedidos');cy.contains('[data-cy=pedido-admin]','EM TRANSPORTE').within(()=>cy.get('[data-cy=confirmar-entrega]').click());
  cy.visit('/admin/grafico');filtros(['Literatura'],'2026-01-01','2026-12-31');consultar();valor('03/2026','Literatura',12);
  cy.task('grafico:oracle').then(rows=>expect(Number(rows.find(r=>r.categoria==='Literatura'&&r.mes==='03/2026').valor)).eq(12));
 });
 it('RF0055 cenário 7: administrador autorizado e acesso anônimo ou contexto de cliente negado',()=>{
  cy.clearCookies();cy.request({url:'/admin/grafico',failOnStatusCode:false}).its('status').should('eq',403);
  cy.request({url:'/admin/grafico/dados?inicio=2026-01-01&fim=2026-03-31&categorias=Literatura&perfil=ADMIN',failOnStatusCode:false}).its('status').should('eq',403);
  cy.visit('/livros');cy.get('[data-cy=selecionar-cliente] select option').eq(1).invoke('val').then(id=>{cy.get('[data-cy=selecionar-cliente] select').select(id);cy.get('[data-cy=selecionar-cliente] button').click();});
  cy.request({url:'/admin/grafico',failOnStatusCode:false}).its('status').should('eq',403);
  login();cy.visit('/admin/grafico');cy.get('h1').should('contain','Histórico de vendas');
 });
 it('RNF0011 cenário 8: dez consultas reais respondem e renderizam em até um segundo',()=>{
  cy.request('/admin/grafico').then(r=>expect(r.duration,'página de consulta em ms').at.most(1000));
  const tempos=[];filtros(['Literatura','Tecnologia','História']);
  for(let i=0;i<10;i++){consultar();cy.get('[data-cy=resultado-historico]').invoke('attr','data-tempo-ms').then(t=>{const ms=Number(t);expect(ms,'consulta '+(i+1)).at.most(1000);tempos.push(ms);});}
  cy.then(()=>cy.writeFile('output/testes/grafico/tempos.json',{unidade:'ms',tempos,maximo:Math.max(...tempos),limite:1000}));
 });
 it('RF0055 validações: rejeita período invertido e categorias ausentes sem mostrar gráfico antigo',()=>{
  filtros();consultar();filtros(['Literatura'],'2026-03-31','2026-01-01');cy.get('[data-cy=consultar-historico]').click();cy.get('[data-cy=erro-historico]').should('contain','anterior ou igual');cy.get('[data-cy=resultado-historico]').should('not.be.visible');
  filtros([]);cy.get('[data-cy=consultar-historico]').click();cy.get('[data-cy=erro-historico]').should('contain','ao menos uma');
  cy.request({url:'/admin/grafico/dados?inicio=abc&fim=2026-01-01&categorias=Literatura',failOnStatusCode:false}).its('status').should('eq',400);
 });
 it('RF0055 limites: inclui o último instante do fim e exclui vendas fora do intervalo',()=>{
  filtros(['Literatura'],'2026-01-31','2026-01-31');consultar();valor('01/2026','Literatura',12);
  filtros(['Literatura'],'2026-01-01','2026-01-01');consultar();valor('01/2026','Literatura',0);
 });
 it('RF0055 ausência de vendas: período vazio apresenta zero e mensagem adequada',()=>{
  filtros(['Tecnologia'],'2027-01-01','2027-02-28');consultar();valor('01/2027','Tecnologia',0);valor('02/2027','Tecnologia',0);cy.get('#situacao-historico').should('contain','Sem vendas');
 });
});
