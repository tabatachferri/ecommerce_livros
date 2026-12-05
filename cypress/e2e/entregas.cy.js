// Intervenção: RF0039/RN0039 e RF0040/RN0040 são demonstrados após a aprovação e a baixa de estoque.
// npm run test:e2e:entregas executa esta suíte; preparação e caminho principal utilizam a interface real.
describe('Despacho e confirmação da entrega — DRS', () => {
  const marca = Date.now();
  let sequencia = 0;
  let cliente;
  let livros;
  let pedidoId;
  let adminCsrf;
  let despachadoEm;
  let entregueEm;

  // Intervenção: cadastra livros e entradas por formulários, com dados independentes em cada teste.
  function cadastrarLivro(indice, custo) {
    const titulo = `Livro entrega ${marca}-${sequencia}-${indice}`;
    cy.visit('/admin/livros');
    const campos = { titulo, autor: 'Autor entrega', categorias: 'Literatura', ano: '2026',
      editora: 'Editora HF', edicao: '1', isbn: `${marca}${sequencia}${indice}`, paginas: '120',
      sinopse: 'Massa sintética de despacho e confirmação de entrega.', altura: '20', largura: '15',
      profundidade: '2', peso: '0.5', codigoBarras: `${marca}${sequencia}${indice}` };
    for (const [nome, valor] of Object.entries(campos)) cy.get(`[name="${nome}"]`).type(valor, { delay: 0 });
    cy.get('[name="grupo"]').select('Padrao');
    cy.get('[data-cy="salvar-livro"]').click();
    cy.get('[name="livroId"] option').contains(titulo).invoke('val').then(id => {
      livros[indice] = { id, titulo };
      cy.get('[name="livroId"]').select(id);
      cy.get('[name="quantidade"]').type('20');
      cy.get('[name="custo"]').type(String(custo));
      cy.get('[name="fornecedor"]').select('Distribuidora HF');
      cy.get('[data-cy="salvar-estoque"]').click();
      cy.get('[data-cy="sucesso"]').should('contain', 'registrada');
    });
  }

  // Intervenção: o identificador só é usado depois de concluído o cadastro na fila do Cypress.
  function adicionar(indice, quantidade) {
    return cy.then(() => {
      cy.visit('/livros');
      cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"]`).within(() => {
        cy.get('[name="quantidade"]').clear().type(String(quantidade));
        cy.get('[data-cy="adicionar"]').click();
      });
    });
  }

  // Intervenção: selecionar o cliente abre outro carrinho sem reaproveitar aquele já finalizado.
  function abrirCarrinho() {
    return cy.then(() => {
      cy.visit('/livros');
      cy.get('[data-cy="selecionar-cliente"] select').select(cliente.id);
      cy.get('[data-cy="selecionar-cliente"] button').click();
      cy.get('[data-cy="cliente-compra"]').should('have.text', cliente.nome);
    });
  }

  // Intervenção: dois livros, quantidades 2/1 e cartão sintético geram pedido de R$54 sem baixa inicial.
  function criarPedido(numero = '4111111111111111') {
    adicionar(0, 2);
    adicionar(1, 1);
    cy.get('[data-cy="iniciar-compra"]').click();
    cy.get('[data-cy="endereco-perfil"] [name="enderecoId"] option').eq(1).invoke('val').then(id => {
      cy.get('[data-cy="endereco-perfil"] select').select(id);
      cy.get('[data-cy="endereco-perfil"] button').click();
    });
    // RF0034: subtotal=2×12+18=42; frete SP=8+2×ceil(1,5)=12; total=54.
    cy.get('[data-cy="total"]').should('have.text', '54.00');
    cy.get('[data-cy="novo-cartao"] summary').click();
    cy.get('[data-cy="cartao-novo"]').within(() => {
      cy.get('[name="numero"]').type(numero, { log: false });
      cy.get('[name="nomeImpresso"]').type('Cliente sintético entrega');
      cy.get('[name="bandeira"]').select('Visa');
      cy.get('[name="codigoSeguranca"]').type('123', { log: false });
      cy.get('[name="valor"]').clear().type('54');
      cy.get('button').click();
    });
    cy.get('[data-cy="finalizar"]').click();
    cy.location('pathname').should('match', /^\/pedido\/\d+$/);
    cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
    cy.get('[data-cy="pedido-id"]').invoke('text').then(texto => {
      pedidoId = texto.trim();
      expect(pedidoId, 'pedido persistido').to.match(/^\d+$/);
    });
  }

  // Intervenção: a sessão administrativa e seu token são obtidos pelo login, sem credenciais reais.
  function entrarAdmin(senha = 'Entrega@2026', sucesso = true) {
    cy.visit('/admin/acesso');
    cy.get('[name="usuario"]').type('admin.hf');
    cy.get('[name="senha"]').type(senha, { log: false });
    cy.get('[name="_csrf"]').invoke('val').should('be.a', 'string').and('not.be.empty');
    cy.get('[data-cy="entrar-admin"]').click();
    if (sucesso) {
      cy.location('pathname').should('eq', '/admin/pedidos');
      cy.get('[name="_csrf"]').first().invoke('val').then(token => {
        expect(token, 'token da sessão administrativa').to.be.a('string').and.not.be.empty;
        adminCsrf = token;
      });
    }
  }

  // Intervenção: aprovação/reprovação continua ocorrendo pelo comando de validação na listagem real.
  function validarPagamento(status = 'APROVADA') {
    return cy.then(() => {
      cy.visit('/admin/pedidos');
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="validar-pagamento"]`).click();
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', status);
    });
  }

  // Intervenção: cada mudança principal usa o botão autorizado e confirma a persistência após reload.
  function mudarPelaInterface(acao, status) {
    return cy.then(() => {
      cy.visit('/admin/pedidos');
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="${acao}"]`).click();
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', status);
      cy.reload();
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', status);
    });
  }

  // Intervenção: chamadas diretas ficam restritas às guardas e aos reenvios que a interface esconde.
  function requisitar(acao, { csrf = 'correto', inexistente = false, esperado = 302 } = {}) {
    return cy.then(() => {
      const corpo = csrf === 'ausente' ? {} : { _csrf: csrf === 'invalido' ? `${adminCsrf}-invalido` : adminCsrf };
      return cy.request({ method: 'POST', url: `/admin/pedidos/${inexistente ? '2147483647' : pedidoId}/${acao}`,
        form: true, body: corpo, followRedirect: false, failOnStatusCode: false });
    }).then(resposta => {
      expect(resposta.status, `resposta de ${acao}`).to.eq(esperado);
      if (esperado === 302) cy.visit('/admin/pedidos');
    });
  }

  // Intervenção: confirma saldos de ambos os itens para detectar uma nova baixa indevida nas entregas.
  function conferirEstoque(quantidadeA = 18, quantidadeB = 19) {
    return cy.then(() => {
      cy.visit('/livros');
      for (const [indice, quantidade] of [[0, quantidadeA], [1, quantidadeB]]) {
        cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"] [data-cy="estoque"]`)
          .should('have.text', String(quantidade));
      }
    });
  }

  // Intervenção: verifica a mesma transação e os dados originais da compra após cada estado logístico.
  function conferirCliente(status, ranking = '1') {
    return cy.then(() => {
      cy.visit(`/clientes/${cliente.id}/transacoes`);
      cy.get('[data-cy="transacao"]').should('have.length', 1);
      cy.contains('[data-cy="transacao"]', `Pedido #${pedidoId}`).should('contain', status);
      cy.get('[data-cy="ranking"]').should('have.text', ranking);
      cy.visit(`/pedido/${pedidoId}`);
      cy.get('[data-cy="pedido-status"]').should('have.text', status);
      cy.get('[data-cy="pedido-total"]').should('have.text', '54.00');
      cy.get('[data-cy="pedido-item"]').should('have.length', 2);
      for (const [indice, quantidade] of [[0, 2], [1, 1]]) {
        cy.contains('[data-cy="pedido-item"]', livros[indice].titulo).find('td').eq(1)
          .should('have.text', String(quantidade));
      }
    });
  }

  // Intervenção: guarda os horários exibidos e exige valores persistidos, sem recriá-los nos reenvios.
  function guardarDatas(entregue = false) {
    cy.then(() => {
      cy.visit('/admin/pedidos');
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="despachado-em"]`)
        .invoke('text').then(texto => {
          expect(texto.trim(), 'data/hora do despacho').to.match(/\d/);
          despachadoEm = texto;
        });
      if (entregue) {
        cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="entregue-em"]`)
          .invoke('text').then(texto => {
            expect(texto.trim(), 'data/hora da entrega').to.match(/\d/);
            entregueEm = texto;
          });
      }
    });
  }

  // Intervenção RNF0012: cada mudança efetiva tem um log com o usuário autenticado e o pedido correto.
  function conferirAuditoria() {
    cy.visit('/admin/operacoes');
    cy.get('[data-cy="log-compra"]').then(registros => {
      for (const operacao of ['DESPACHAR_PEDIDO', 'CONFIRMAR_ENTREGA']) {
        const encontrados = [...registros].filter(registro => registro.querySelector('h2').textContent === operacao
          && registro.querySelector('p').textContent === pedidoId);
        expect(encontrados, `${operacao} uma vez`).to.have.length(1);
        expect(encontrados[0].textContent).to.contain('admin.hf').and.contain('Antes').and.contain('Depois');
      }
    });
    cy.get('body').should('not.contain', '4111111111111111').and('not.contain', 'Entrega@2026');
  }

  beforeEach(() => {
    // Intervenção: nenhuma situação de um teste depende de pedidos ou sessões criados por outro.
    sequencia++;
    livros = [];
    pedidoId = undefined;
    adminCsrf = undefined;
    despachadoEm = undefined;
    entregueEm = undefined;
    cy.cadastrarCliente().then(cadastrado => { cliente = cadastrado; });
    cadastrarLivro(0, 10);
    cadastrarLivro(1, 15);
    abrirCarrinho();
    criarPedido();
  });

  it('RF0039/RN0039/RF0040/RN0040/RNF0012: despacha e confirma entrega com histórico, datas e estoque preservados', () => {
    entrarAdmin();
    validarPagamento();
    conferirCliente('APROVADA');
    conferirEstoque();
    mudarPelaInterface('despachar-pedido', 'EM TRANSPORTE');
    guardarDatas();
    conferirCliente('EM TRANSPORTE');
    cy.get('[data-cy="despachado-em"]').invoke('text').should('match', /\d/);
    cy.get('[data-cy="entregue-em"]').should('not.exist');
    conferirEstoque();
    mudarPelaInterface('confirmar-entrega', 'ENTREGUE');
    guardarDatas(true);
    conferirCliente('ENTREGUE');
    cy.get('[data-cy="despachado-em"]').invoke('text').should('match', /\d/);
    cy.get('[data-cy="entregue-em"]').invoke('text').should('match', /\d/);
    conferirEstoque();
    conferirAuditoria();
    cy.screenshot('RF0039-RF0040-despacho-entrega-auditoria', { capture: 'viewport' });
  });

  it('RF0039/RF0040: chamadas sem administrador autenticado retornam 403 e não mudam o pedido', () => {
    requisitar('despachar', { csrf: 'ausente', esperado: 403 });
    requisitar('confirmar-entrega', { csrf: 'ausente', esperado: 403 });
    cy.visit('/admin/pedidos');
    cy.get('[data-cy="despachar-pedido"]').should('not.exist');
    cy.get('[data-cy="confirmar-entrega"]').should('not.exist');
    conferirCliente('EM PROCESSAMENTO', '0');
    conferirEstoque(20, 20);
  });

  it('RF0039/RF0040: senha administrativa inválida não libera os comandos de despacho e entrega', () => {
    entrarAdmin('SenhaIncorreta@2026', false);
    cy.get('[data-cy="erro-acesso"]').invoke('text').should('match', /usu[aá]rio|senha|acesso|credenciais/i);
    requisitar('despachar', { csrf: 'ausente', esperado: 403 });
    cy.visit('/admin/pedidos');
    cy.get('[data-cy="despachar-pedido"]').should('not.exist');
    conferirCliente('EM PROCESSAMENTO', '0');
    conferirEstoque(20, 20);
  });

  it('RF0039/RF0040: token ausente ou incorreto retorna 403 mesmo com administrador autenticado', () => {
    entrarAdmin();
    validarPagamento();
    for (const acao of ['despachar', 'confirmar-entrega']) {
      requisitar(acao, { csrf: 'ausente', esperado: 403 });
      requisitar(acao, { csrf: 'invalido', esperado: 403 });
    }
    conferirCliente('APROVADA');
    cy.get('[data-cy="despachado-em"]').should('not.exist');
    cy.get('[data-cy="entregue-em"]').should('not.exist');
    conferirEstoque();
  });

  it('RF0039/RN0039/RF0040/RN0040: rejeita entrega antecipada e despacho de pedido reprovado', () => {
    entrarAdmin();
    // Intervenção RN0039: pedido em processamento também não pode ser despachado por uma requisição direta.
    requisitar('despachar');
    cy.get('[data-cy="erro-entrega"]').should('contain', 'APROVADA');
    requisitar('confirmar-entrega');
    cy.get('[data-cy="erro-entrega"]').should('be.visible');
    conferirCliente('EM PROCESSAMENTO', '0');
    validarPagamento();
    requisitar('confirmar-entrega');
    cy.get('[data-cy="erro-entrega"]').should('be.visible');
    conferirCliente('APROVADA');
    // Intervenção: segundo pedido do mesmo cliente é reprovado pela operadora sintética, mantendo a baixa anterior.
    abrirCarrinho();
    criarPedido('4000000000000002');
    validarPagamento('REPROVADA');
    requisitar('despachar');
    cy.get('[data-cy="erro-entrega"]').should('be.visible');
    requisitar('confirmar-entrega');
    cy.get('[data-cy="erro-entrega"]').should('be.visible');
    cy.then(() => {
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', 'REPROVADA');
      cy.visit(`/clientes/${cliente.id}/transacoes`);
      cy.get('[data-cy="transacao"]').should('have.length', 2);
      cy.contains('[data-cy="transacao"]', `Pedido #${pedidoId}`).should('contain', 'REPROVADA');
      cy.get('[data-cy="ranking"]').should('have.text', '1');
    });
    conferirEstoque();
  });

  it('RF0039/RF0040/RNF0012: reenvios e despacho atrasado preservam o estado final, as datas e um log por mudança', () => {
    entrarAdmin();
    validarPagamento();
    mudarPelaInterface('despachar-pedido', 'EM TRANSPORTE');
    guardarDatas();
    requisitar('despachar');
    cy.then(() => {
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', 'EM TRANSPORTE');
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="despachado-em"]`)
        .should('have.text', despachadoEm);
    });
    mudarPelaInterface('confirmar-entrega', 'ENTREGUE');
    guardarDatas(true);
    requisitar('confirmar-entrega');
    requisitar('despachar');
    cy.then(() => {
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"]`).within(() => {
        cy.get('[data-cy="status-validacao"]').should('have.text', 'ENTREGUE');
        cy.get('[data-cy="despachado-em"]').should('have.text', despachadoEm);
        cy.get('[data-cy="entregue-em"]').should('have.text', entregueEm);
        cy.get('[data-cy="despachar-pedido"]').should('not.exist');
        cy.get('[data-cy="confirmar-entrega"]').should('not.exist');
      });
    });
    // Intervenção: a consulta do resultado financeiro após a entrega não desfaz o avanço logístico.
    validarPagamento('ENTREGUE');
    conferirCliente('ENTREGUE');
    conferirEstoque();
    conferirAuditoria();
  });

  it('RF0039/RF0040: pedido inexistente apresenta mensagem e preserva os pedidos e estoques existentes', () => {
    entrarAdmin();
    for (const acao of ['despachar', 'confirmar-entrega']) {
      requisitar(acao, { inexistente: true });
      cy.get('[data-cy="erro-entrega"]').should('contain', 'Pedido não encontrado');
    }
    conferirCliente('EM PROCESSAMENTO', '0');
    conferirEstoque(20, 20);
  });
});
