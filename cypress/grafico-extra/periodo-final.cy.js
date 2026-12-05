describe('Período exato da entrega final',()=>{
 it('consulta de 10/11/2025 a 15/03/2026 apresenta cinco meses e valores de vendas',()=>{
  cy.visit('/admin/acesso');cy.get('[name=usuario]').type('admin.hf');cy.get('[name=senha]').type('Entrega@2026',{log:false});cy.get('[data-cy=entrar-admin]').click();
  cy.visit('/admin/grafico');cy.get('[name=inicio]').clear().type('2025-11-10');cy.get('[name=fim]').clear().type('2026-03-15');cy.get('[name=categorias]').check();
  cy.intercept('GET','/admin/grafico/dados*').as('periodo');cy.get('[data-cy=consultar-historico]').click();
  cy.wait('@periodo').then(r=>{expect(r.response.statusCode).eq(200);expect(r.response.body.meses).deep.eq(['11/2025','12/2025','01/2026','02/2026','03/2026']);expect(r.response.body.series.some(s=>s.valores.some(v=>Number(v)>0))).eq(true);});
  cy.get('[data-cy=resultado-historico]').should('be.visible');cy.screenshot('periodo-exato-entrega-final',{capture:'viewport'});
 });
});
