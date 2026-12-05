// Intervenção: comandos compartilham preenchimento, mas cada caso cria seu próprio cadastro pela UI.
let sequencia = 0;
const execucao = Date.now() % 10000000;

function cpfValido() {
  const digits = String(100000000 + execucao * 10 + (++sequencia)).slice(-9).split('').map(Number);
  for (let length = 9; length <= 10; length++) {
    const remainder = (digits.reduce((sum, d, index) => sum + d * (length + 1 - index), 0) * 10) % 11;
    digits.push(remainder === 10 ? 0 : remainder);
  }
  return digits.join('');
}

Cypress.Commands.add('dadosCliente', () => {
  const cpf = cpfValido();
  return cy.wrap({ nome: `Cliente teste ${cpf}`, genero: 'Feminino', dataNascimento: '1995-05-20', cpf,
    email: `cliente${cpf}@exemplo.com`, tipoTelefone: 'Celular', ddd: '11', telefone: '999998888',
    senha: 'Livraria@2026', confirmacaoSenha: 'Livraria@2026',
    'endereco.apelido': 'Casa principal', 'endereco.tipoResidencia': 'Casa', 'endereco.tipoLogradouro': 'Rua',
    'endereco.logradouro': 'Das Flores', 'endereco.numero': '123', 'endereco.bairro': 'Centro',
    'endereco.cep': '08700000', 'endereco.cidade': 'Mogi das Cruzes', 'endereco.estado': 'SP', 'endereco.pais': 'Brasil' }, { log: false });
});

Cypress.Commands.add('preencherCliente', (dados) => {
  // Intervenção: seletores estáveis por name, sem depender de posição visual ou texto fictício.
  // Cadastro: seleciona UF antes da cidade e usa select() nas novas caixas de opções.
  const campos=Object.entries(dados).filter(([name])=>name!=='id'&&!name.endsWith('.apelido'));
  campos.sort(([a],[b])=>(a.endsWith('.cidade')?1:0)-(b.endsWith('.cidade')?1:0));
  for (const [name,value] of campos) {
    cy.get(`[name="${name}"]`).then($campo=>{
      if($campo.is('select')) cy.wrap($campo).select(name==='endereco.cidade'&&!dados['endereco.estado']?'':value||'');
      else {cy.wrap($campo).clear();if(value)cy.wrap($campo).type(value,{delay:0,log:!name.toLowerCase().includes('senha')});}
    });
  }
});

Cypress.Commands.add('cadastrarCliente', () => {
  return cy.dadosCliente().then((dados) => {
    cy.visit('/cadastro'); cy.preencherCliente(dados); cy.get('[data-cy="salvar"]').click();
    cy.get('[data-cy="sucesso"]').should('contain', 'Cliente cadastrado');
    return cy.contains('[data-cy="cliente"]', dados.nome).invoke('attr', 'data-id').then(id => ({ ...dados, id }));
  });
});

Cypress.Commands.add('linhaCliente', (id) => cy.get(`[data-cy="cliente"][data-id="${id}"]`));
Cypress.Commands.add('enviarSemHtml', () => {
  // Intervenção: desabilita só validação do navegador para comprovar também o servidor pela interface.
  cy.get('form[method="post"]').last().invoke('attr', 'novalidate', 'novalidate');
  cy.get('[data-cy="salvar"]').click();
});
