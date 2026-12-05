// Intervenção: demonstração funcional da criação de pedido; preparação feita pelas funcionalidades da UI.
// Apenas cupons são pré-carregados no perfil e2e, conforme autorização do enunciado.
describe('Criação de pedido — caminho feliz e regras do DRS', () => {
  let cliente;
  const livros = [];
  const marca = Date.now();
  // Intervenção: cada caso possui livros próprios para não disputar reservas pendentes de outros testes.
  let casoSequencia = 0;
  // Intervenção: escolhe um lote de cupons ainda não usado nesta base, sem API de preparação.
  let lote;

  function criarLivro(indice, custo, estoque = 20) {
    const titulo = `Livro pedido ${marca}-${casoSequencia}-${indice}`;
    cy.visit('/admin/livros');
    const campos = { titulo, autor: 'Autor da demonstração', categorias: 'Literatura, Educação', ano: '2026',
      editora: 'Editora HF', edicao: '1', isbn: `${marca}${casoSequencia}${indice}`, paginas: '120', sinopse: 'Livro cadastrado pela interface para a apresentação.',
      altura: '20', largura: '15', profundidade: '2', peso: '0.5', codigoBarras: `${marca}${casoSequencia}${indice}` };
    for (const [nome, valor] of Object.entries(campos)) cy.get(`[name="${nome}"]`).type(valor, { delay: 0 });
    cy.get('[name="grupo"]').select('Padrao'); cy.get('[data-cy="salvar-livro"]').click();
    cy.get('[name="livroId"] option').contains(titulo).invoke('val').then(id => {
      livros[indice] = { id, titulo };
      if (estoque > 0) {
        cy.get('[name="livroId"]').select(id); cy.get('[name="quantidade"]').type(String(estoque));
        cy.get('[name="custo"]').type(String(custo)); cy.get('[name="fornecedor"]').select('Distribuidora HF');
        cy.get('[data-cy="salvar-estoque"]').click(); cy.get('[data-cy="sucesso"]').should('contain', 'registrada');
      }
    });
  }
  function adicionar(indice, quantidade = 1) {
    // Intervenção: consulta o ID somente após concluir os cadastros anteriores na fila assíncrona.
    return cy.then(() => {
      cy.visit('/livros');
      cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"]`).within(() => {
        cy.get('[name="quantidade"]').clear().type(String(quantidade)); cy.get('[data-cy="adicionar"]').click();
      });
    });
  }
  function enderecoPerfil() {
    cy.get('[data-cy="endereco-perfil"] [name="enderecoId"] option').eq(1).invoke('val').then(id => {
      cy.get('[data-cy="endereco-perfil"] select').select(id); cy.get('[data-cy="endereco-perfil"] button').click();
    });
    cy.get('[data-cy="endereco-selecionado"]').should('contain', 'Das Flores');
  }
  function checkout() {
    adicionar(0); adicionar(1); cy.get('[data-cy="iniciar-compra"]').click(); enderecoPerfil();
    // RF0034: R$ 12 + R$ 18 em livros; SP, 1 kg => frete R$ 10; total R$ 40.
    cy.get('[data-cy="frete"]').should('have.text', '10.00'); cy.get('[data-cy="total"]').should('have.text', '40.00');
  }
  function cartaoPerfil(indice, valor) {
    cy.get('[data-cy="cartao-perfil"] [name="cartaoId"] option').eq(indice + 1).invoke('val').then(id => {
      cy.get('[data-cy="cartao-perfil"] select').select(id);
      cy.get('[data-cy="cartao-perfil"] [name="valor"]').clear().type(String(valor));
      cy.get('[data-cy="cartao-perfil"] button').click();
    });
  }
  function aplicar(codigos) {
    cy.get('[data-cy="cupons-form"] input').clear().type(codigos); cy.get('[data-cy="cupons-form"] button').click();
  }
  function finalizar() {
    cy.get('[data-cy="finalizar"]').click(); cy.location('pathname').should('match', /^\/pedido\/\d+$/);
    cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
    cy.get('[data-cy="pedido-item"]').should('have.length', 2);
    cy.get('[data-cy="pedido-id"]').invoke('text').then(id => {
      cy.reload(); cy.get('[data-cy="pedido-id"]').should('have.text', id);
      cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
    });
  }
  function enderecoNovo(incorporar, estado = 'SP') {
    cy.get('[data-cy="novo-endereco"] summary').click();
    const campos = { apelido: 'Entrega do pedido', tipoResidencia: 'Apartamento', tipoLogradouro: 'Avenida', logradouro: 'Nova entrega',
      numero: '45', bairro: 'Centro', cep: '08700000', cidade: 'Mogi das Cruzes', estado, pais: 'Brasil' };
    cy.get('[data-cy="endereco-novo"]').within(() => {
      for (const [nome, valor] of Object.entries(campos)) cy.get(`[name="${nome}"]`).type(valor, { delay: 0 });
      if (incorporar) cy.get('[name="incorporar"]').check(); cy.get('button').click();
    });
  }
  function cartaoNovo(incorporar) {
    cy.get('[data-cy="novo-cartao"] summary').click(); cy.get('[data-cy="cartao-novo"]').within(() => {
      cy.get('[name="numero"]').type('5555555555554444', { log: false }); cy.get('[name="nomeImpresso"]').type('Cliente compra');
      cy.get('[name="bandeira"]').select('Mastercard'); cy.get('[name="codigoSeguranca"]').type('123', { log: false });
      if (incorporar) cy.get('[name="incorporar"]').check(); cy.get('button').click();
    });
  }

  before(() => {
    cy.cadastrarCliente().then(c => {
      cliente = c;
      // Pré-condição: dois cartões são cadastrados antes de iniciar qualquer pedido.
      for (const [numero, bandeira] of [['4111111111111111', 'Visa'], ['5555555555554444', 'Mastercard']]) {
        cy.visit(`/clientes/${c.id}/cartoes`); cy.get('[name="numero"]').type(numero, { log: false });
        cy.get('[name="nomeImpresso"]').type(c.nome); cy.get('[name="bandeira"]').select(bandeira);
        cy.get('[name="codigoSeguranca"]').type('123', { log: false }); cy.get('[data-cy="salvar"]').click();
      }
    });
  });
  beforeEach(() => {
    // Intervenção: conserva estoque físico 20 e o livro indisponível, isolando apenas a identidade dos livros.
    casoSequencia++;
    livros.length = 0;
    criarLivro(0, 10); criarLivro(1, 15); criarLivro(2, 10, 0);
    cy.visit('/livros'); cy.get('[data-cy="selecionar-cliente"] select').select(cliente.id);
    cy.get('[data-cy="selecionar-cliente"] button').click(); cy.get('[data-cy="cliente-compra"]').should('have.text', cliente.nome);
    cy.then(() => {
      if (lote !== undefined) return;
      // Intervenção: consulta o lote uma única vez no primeiro checkout e limpa sua reserva pela UI.
      // Ao esgotar os 50 lotes de demonstração, reinicie somente o servidor e2e.
      checkout();
      cy.get('[data-cy="cupom-disponivel"]').then(lista => {
        const disponiveis = new Set([...lista].map(e => e.getAttribute('data-codigo')));
        lote = Array.from({ length: 50 }, (_, i) => i + 1).find(i => [20, 30, 35, 40, 50].every(v => disponiveis.has(`DEMO-T${v}-${i}`)));
        expect(lote, 'lote completo de cupons disponível; reinicie o servidor e2e se esgotado').to.be.a('number');
      });
      cy.visit('/carrinho');
      cy.get('[data-cy="remover-item"]').first().click();
      cy.get('[data-cy="remover-item"]').first().click();
      cy.get('[data-cy="item-carrinho"]').should('not.exist');
    });
  });

  it('RF0031/RF0032/RN0031: inclui mais de um livro, edita quantidade, remove e rejeita estoque insuficiente', () => {
    adicionar(0, 2); adicionar(1);
    cy.get('[data-cy="item-carrinho"]').should('have.length', 2);
    cy.get(`[data-livro="${livros[0].id}"]`).within(() => {
      cy.get('[name="quantidade"]').clear().type('3'); cy.get('[data-cy="alterar-quantidade"]').click();
    });
    cy.get(`[data-livro="${livros[0].id}"] [name="quantidade"]`).should('have.value', '3');
    cy.get(`[data-livro="${livros[0].id}"]`).within(() => {
      cy.get('[name="quantidade"]').clear().type('21'); cy.get('[data-cy="quantidade-form"]').invoke('attr', 'novalidate', 'novalidate');
      cy.get('[data-cy="alterar-quantidade"]').click();
    });
    cy.get('[data-cy="erro-compra"]').should('contain', 'RN0031');
    cy.get(`[data-livro="${livros[0].id}"] [name="quantidade"]`).should('have.value', '3');
    cy.get(`[data-livro="${livros[1].id}"] [data-cy="remover-item"]`).click(); cy.get('[data-cy="item-carrinho"]').should('have.length', 1);
    cy.visit('/livros'); cy.get(`[data-id="${livros[2].id}"] [data-cy="adicionar"]`).should('be.disabled');
    // RN0031: também prova a proteção no servidor usando a UI com a restrição HTML desabilitada pelo teste.
    cy.get(`[data-id="${livros[2].id}"]`).within(() => {
      cy.get('form').invoke('attr', 'novalidate', 'novalidate'); cy.get('[data-cy="adicionar"]').invoke('prop', 'disabled', false).click();
    });
    cy.get('[data-cy="erro-compra"]').should('contain', 'RN0031');
  });
  it('RF0033-RF0038: compra com endereço e cartão do perfil fica EM PROCESSAMENTO e estoque é preservado', () => {
    checkout(); cartaoPerfil(0, 40); finalizar(); cy.get('[data-cy="pedido-pagamento"]').should('have.length', 1);
    cy.get('[data-cy="pedido-endereco"]').should('contain', 'Das Flores'); cy.get('[data-cy="pedido-total"]').should('have.text', '40.00');
    // Captura a área visível para evitar erro de composição de página longa no Electron.
    cy.screenshot('RF0038-pedido-em-processamento', { capture: 'viewport' });
    cy.visit('/livros'); cy.get(`[data-id="${livros[0].id}"] [data-cy="estoque"]`).should('have.text', '20');
  });
  it('RF0035/RF0036/RN0023-RN0025: compra com novo endereço e cartão incorporados ao perfil', () => {
    adicionar(0); adicionar(1); cy.get('[data-cy="iniciar-compra"]').click(); enderecoNovo(true); cartaoNovo(true); finalizar();
    cy.get('[data-cy="pedido-endereco"]').should('contain', 'Nova entrega');
    cy.visit(`/clientes/${cliente.id}/enderecos`); cy.get('body').should('contain', 'Entrega do pedido');
    cy.visit(`/clientes/${cliente.id}/cartoes`); cy.get('[data-cy="cartao"]').should('have.length', 3);
  });
  it('RF0035/RF0036: novo endereço e cartão podem ser usados sem incorporá-los ao perfil', () => {
    let enderecosAntes;
    cy.visit(`/clientes/${cliente.id}/enderecos`); cy.get('[data-cy="endereco"]').its('length').then(q => { enderecosAntes = q; });
    cy.visit(`/clientes/${cliente.id}/cartoes`); cy.get('[data-cy="cartao"]').its('length').then(antes => {
      adicionar(0); adicionar(1); cy.get('[data-cy="iniciar-compra"]').click(); enderecoNovo(false); cartaoNovo(false); finalizar();
      cy.visit(`/clientes/${cliente.id}/cartoes`); cy.get('[data-cy="cartao"]').should('have.length', antes);
    });
    cy.visit(`/clientes/${cliente.id}/enderecos`);
    // RF0035: compara a contagem anterior para funcionar também quando executado isoladamente.
    cy.get('[data-cy="endereco"]').then(lista => expect(lista.length).to.eq(enderecosAntes));
  });
  it('RN0034/RF0036: paga com dois cartões, cada um acima de R$ 10,00', () => {
    checkout(); cartaoPerfil(0, 20); cartaoPerfil(1, 20); finalizar();
    cy.get('[data-cy="pedido-pagamento"]').should('have.length', 2).each(p => expect(p.text()).to.contain('20.00'));
  });
  it('RF0034: recalcula o frete ao alterar itens e endereço de entrega', () => {
    checkout(); cy.visit('/carrinho');
    cy.get(`[data-livro="${livros[0].id}"]`).within(() => {
      cy.get('[name="quantidade"]').clear().type('3'); cy.get('[data-cy="alterar-quantidade"]').click();
    });
    cy.get('[data-cy="iniciar-compra"]').click(); cy.get('[data-cy="frete"]').should('have.text', '12.00');
    enderecoNovo(false, 'RJ'); cy.get('[data-cy="frete"]').should('have.text', '16.00'); cy.get('[data-cy="total"]').should('have.text', '70.00');
  });
  it('RN0035/RF0037: usa cupom de troca integral e paga R$ 5,00 no cartão', () => {
    checkout(); aplicar(`DEMO-T35-${lote}`); cy.get('[data-cy="restante"]').should('have.text', '5.00');
    cartaoPerfil(0, 5); finalizar(); cy.get('[data-cy="pedido-cupom"]').should('contain', '35.00'); cy.get('[data-cy="pedido-pagamento"]').should('contain', '5.00');
  });
  it('RN0033/RN0035/RF0037: combina um promocional, cupom de troca e cartão pelo saldo exato', () => {
    checkout(); aplicar(`DEMO-P5,DEMO-T30-${lote}`); cartaoPerfil(0, 5); finalizar(); cy.get('[data-cy="pedido-cupom"]').should('have.length', 2);
  });
  it('RN0036/RF0038: cupons acima do total emitem cupom de troca pela diferença', () => {
    checkout(); aplicar(`DEMO-T50-${lote}`); cy.get('[data-cy="restante"]').should('have.text', '0.00'); finalizar();
    cy.get('[data-cy="diferenca-cupom"]').should('have.text', '10.00'); cy.get('[data-cy="cupom-gerado"]').should('contain', 'TROCA-');
    cy.get('[data-cy="pedido-pagamento"]').should('not.exist'); // Captura a área visível para evitar erro de composição de página longa no Electron.
    cy.screenshot('RN0036-cupom-diferenca', { capture: 'viewport' });
  });
  it('RN0033/RN0036: rejeita dois promocionais e cupons desnecessários', () => {
    checkout(); aplicar('DEMO-P5,DEMO-P3'); cy.get('[data-cy="erro-compra"]').should('contain', 'RN0033');
    // R$ 40 já cobre a compra; acrescentar R$ 20 seria desnecessário.
    aplicar(`DEMO-T20-${lote},DEMO-T40-${lote}`);
    cy.get('[data-cy="erro-compra"]').should('contain', 'RN0036'); cy.get('[data-cy="valor-cupons"]').should('have.text', '0.00');
  });
  it('RF0037: cupom de troca utilizado não pode pagar outro pedido', () => {
    checkout(); aplicar(`DEMO-T40-${lote}`); finalizar();
    cy.visit('/livros'); cy.get('[data-cy="selecionar-cliente"] select').select(cliente.id); cy.get('[data-cy="selecionar-cliente"] button').click();
    checkout(); aplicar(`DEMO-T40-${lote}`); cy.get('[data-cy="erro-compra"]').should('contain', 'já utilizado');
  });
  it('RN0034/RN0035: rejeita cartão abaixo de dez sem cupom e pagamento que não fecha o total', () => {
    checkout(); cartaoPerfil(0, 5); cartaoPerfil(1, 35); cy.get('[data-cy="finalizar"]').click();
    cy.get('[data-cy="erro-compra"]').should('contain', 'RN0034');
    cy.get('[data-cy="pagamento"]').last().find('button').click(); cy.get('[data-cy="finalizar"]').click();
    cy.get('[data-cy="erro-compra"]').should('contain', 'exatamente'); cy.location('pathname').should('eq', '/checkout');
  });
  it('RN0023/RN0024/RN0025: rejeita endereço e cartão incompletos e bandeira não cadastrada', () => {
    checkout(); cy.get('[data-cy="novo-endereco"] summary').click();
    cy.get('[data-cy="endereco-novo"]').invoke('attr', 'novalidate', 'novalidate').find('button').click();
    cy.get('[data-cy="erro-compra"]').should('contain', 'RN0023');
    cy.get('[data-cy="novo-cartao"] summary').click(); cy.get('[data-cy="cartao-novo"]').invoke('attr', 'novalidate', 'novalidate').find('button').click();
    cy.get('[data-cy="erro-compra"]').should('contain', 'nomeImpresso');
    cy.get('[data-cy="novo-cartao"] summary').click(); cy.get('[data-cy="cartao-novo"]').within(() => {
      cy.get('[name="numero"]').type('4111111111111111', { log: false }); cy.get('[name="nomeImpresso"]').type('Cliente');
      cy.get('[name="codigoSeguranca"]').type('123', { log: false });
      // Intervenção: alteração única evita que as tentativas automáticas do Cypress dupliquem a opção.
      cy.get('[name="bandeira"]').then(select => { select.append('<option value="Inexistente">Inexistente</option>'); });
      cy.get('[name="bandeira"]').select('Inexistente'); cy.get('button').click();
    });
    cy.get('[data-cy="erro-compra"]').should('contain', 'RN0025');
  });
  it('RNF0012: registra pedido, responsável, data e dados anteriores/posteriores sem cartão completo', () => {
    checkout(); cartaoPerfil(0, 40); finalizar(); cy.visit('/admin/operacoes');
    cy.contains('[data-cy="log-compra"]', 'CRIAR_PEDIDO').should('contain', 'EM PROCESSAMENTO').and('contain', 'operador-local/');
    cy.contains('[data-cy="log-compra"]', 'ADICIONAR_ITEM').should('contain', 'Antes').and('contain', 'Depois');
    cy.get('body').should('not.contain', '4111111111111111'); cy.screenshot('RNF0012-log-pedido', { capture: 'viewport' });
  });
  it('RNF0011: consulta ao catálogo aquecido responde em até um segundo', () => {
    cy.visit('/livros'); let inicio; let duracao;
    cy.intercept('GET', '/livros', req => { inicio = Date.now(); req.on('response', () => { duracao = Date.now() - inicio; }); }).as('catalogo');
    cy.reload(); cy.wait('@catalogo'); cy.then(() => expect(duracao, 'tempo de resposta HTTP em ms').to.be.lessThan(1001));
  });
});
