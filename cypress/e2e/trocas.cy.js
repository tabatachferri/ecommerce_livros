// Intervenção RF0041–RF0045/RF0054/RN0041–RN0043/RN0046: demonstra trocas por item e crédito após recebimento.
// A preparação usa cliente, livros, estoque, compra, pagamento, despacho e entrega pelas telas reais.
describe('Trocas, recebimento e cupons — DRS', () => {
  const marca = Date.now();
  let sequencia = 0;
  let cliente;
  let livros;
  let pedidoId;
  let trocas;
  let formulario;
  let adminCsrf;
  let codigoCupom;

  // Intervenção: cada caso recebe livros e estoques próprios, sem disputar reservas de testes anteriores.
  function cadastrarLivro(indice, custo) {
    const titulo = `Livro troca ${marca}-${sequencia}-${indice}`;
    cy.visit('/admin/livros');
    const campos = { titulo, autor: 'Autor troca', categorias: 'Literatura', ano: '2026',
      editora: 'Editora HF', edicao: '1', isbn: `${marca}${sequencia}${indice}`, paginas: '120',
      sinopse: 'Massa sintética para solicitação e recebimento de trocas.', altura: '20', largura: '15',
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

  // Intervenção: a escolha do cliente fornece o contexto local utilizado nas compras e solicitações próprias.
  function abrirCarrinho(outroCliente = null) {
    return cy.then(() => {
      const selecionado = outroCliente || cliente;
      cy.visit('/livros');
      cy.get('[data-cy="selecionar-cliente"] select').select(selecionado.id);
      cy.get('[data-cy="selecionar-cliente"] button').click();
      cy.get('[data-cy="cliente-compra"]').should('have.text', selecionado.nome);
    });
  }

  function adicionar(indice, quantidade) {
    // Intervenção: o ID só é consultado após o cadastro concluir na fila assíncrona.
    return cy.then(() => {
      cy.visit('/livros');
      cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"]`).within(() => {
        cy.get('[name="quantidade"]').clear().type(String(quantidade));
        cy.get('[data-cy="adicionar"]').click();
      });
    });
  }

  // Intervenção: seleciona o endereço previamente cadastrado, sem inventar dados obrigatórios da troca.
  function iniciarCheckout() {
    cy.get('[data-cy="iniciar-compra"]').click();
    cy.get('[data-cy="endereco-perfil"] [name="enderecoId"] option').eq(1).invoke('val').then(id => {
      cy.get('[data-cy="endereco-perfil"] select').select(id);
      cy.get('[data-cy="endereco-perfil"] button').click();
    });
  }

  function adicionarCartao(valor, numero = '4111111111111111') {
    // Intervenção: usa somente o cartão sintético do simulador e2e, sem cobrança real.
    cy.get('[data-cy="novo-cartao"] summary').click();
    cy.get('[data-cy="cartao-novo"]').within(() => {
      cy.get('[name="numero"]').type(numero, { log: false });
      cy.get('[name="nomeImpresso"]').type('Cliente sintético troca');
      cy.get('[name="bandeira"]').select('Visa');
      cy.get('[name="codigoSeguranca"]').type('123', { log: false });
      cy.get('[name="valor"]').clear().type(String(valor));
      cy.get('button').click();
    });
  }

  // Intervenção: o snapshot original possui A=2×12, B=1×18, frete12 e total54.
  function criarPedido(numero = '4111111111111111') {
    adicionar(0, 2);
    adicionar(1, 1);
    iniciarCheckout();
    cy.get('[data-cy="total"]').should('have.text', '54.00');
    adicionarCartao(54, numero);
    cy.get('[data-cy="finalizar"]').click();
    cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
    cy.get('[data-cy="pedido-id"]').invoke('text').then(texto => {
      pedidoId = texto.trim();
      expect(pedidoId).to.match(/^\d+$/);
    });
  }

  function entrarAdmin() {
    // Intervenção: o token das ações administrativas é obtido após autenticar pela interface.
    cy.visit('/admin/acesso');
    cy.get('[name="usuario"]').type('admin.hf');
    cy.get('[name="senha"]').type('Entrega@2026', { log: false });
    cy.get('[data-cy="entrar-admin"]').click();
    cy.location('pathname').should('eq', '/admin/pedidos');
    cy.get('[name="_csrf"]').first().invoke('val').then(token => { adminCsrf = token; });
  }

  // Intervenção: as pré-condições logísticas também são executadas pelos comandos reais da aplicação.
  function acaoPedido(acao, status) {
    return cy.then(() => {
      cy.visit('/admin/pedidos');
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="${acao}"]`).click();
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', status);
    });
  }

  function entregar() {
    entrarAdmin();
    acaoPedido('validar-pagamento', 'APROVADA');
    acaoPedido('despachar-pedido', 'EM TRANSPORTE');
    acaoPedido('confirmar-entrega', 'ENTREGUE');
  }

  // Intervenção: captura a chave emitida pela UI e as quantidades reais para testar reenvios do mesmo formulário.
  function prepararSolicitacao(quantidadeA, quantidadeB = 0, ignorarLimites = false) {
    return cy.then(() => {
      cy.visit('/minhas-compras');
      cy.get(`[data-cy="compra-cliente"][data-id="${pedidoId}"] [data-cy="solicitar-troca"]`).click();
      for (const [indice, quantidade] of [[0, quantidadeA], [1, quantidadeB]]) {
        const campo = `[data-cy="item-troca"][data-livro="${livros[indice].id}"] input[name^="quantidades"]`;
        // Intervenção: libera o campo esgotado somente para comprovar a recusa do servidor contra saldo zero.
        if (ignorarLimites) cy.get(campo).invoke('prop', 'disabled', false);
        cy.get(campo).clear().type(String(quantidade));
      }
      if (ignorarLimites) cy.get('[data-cy="solicitar-troca-form"]').invoke('attr', 'novalidate', 'novalidate');
      cy.get('[data-cy="solicitar-troca-form"]').then(form => {
        formulario = Object.fromEntries(new FormData(form[0]).entries());
        expect(formulario.chaveSolicitacao, 'chave do formulário emitida pelo servidor').to.be.a('string').and.not.be.empty;
      });
    });
  }

  // Intervenção: estados proibidos expõem itens desabilitados; a guarda usa IDs e chave reais dessa consulta.
  function prepararGuardaEstado() {
    return cy.then(() => {
      cy.visit(`/troca?pedidoId=${pedidoId}`);
      cy.get('[data-cy="confirmar-solicitacao-troca"]').should('be.disabled');
      cy.get('[data-cy="item-troca"]').first().invoke('attr', 'data-item').then(id => {
        cy.get('[name="chaveSolicitacao"]').invoke('val').then(chave => {
          formulario = { chaveSolicitacao: chave, [`quantidades[${id}]`]: '1' };
        });
      });
    });
  }

  // Intervenção: os identificadores das solicitações são lidos da consulta persistida, sem supor sequência de IDs.
  function guardarTrocas() {
    return cy.then(() => {
      cy.visit('/minhas-compras');
      cy.get(`[data-cy="troca-cliente"][data-pedido="${pedidoId}"]`).then(linhas => {
        trocas = [...linhas].map(linha => ({ id: linha.getAttribute('data-id'),
          livro: linha.getAttribute('data-livro'), quantidade: linha.querySelector('[data-cy="troca-quantidade"]').textContent.trim() }));
      });
    });
  }

  function solicitar(quantidadeA, quantidadeB = 0) {
    prepararSolicitacao(quantidadeA, quantidadeB);
    cy.get('[data-cy="confirmar-solicitacao-troca"]').click();
    cy.location('pathname').should('eq', '/minhas-compras');
    cy.get('[data-cy="sucesso"]').should('be.visible');
    guardarTrocas();
  }

  // Intervenção: uma nova solicitação do mesmo item é identificada pelo maior ID lido, independentemente da ordenação visual.
  function ultimaTroca(indice) {
    const candidatas = trocas.filter(troca => troca.livro === livros[indice].id)
      .sort((a, b) => Number(a.id) - Number(b.id));
    expect(candidatas, `solicitação do livro ${indice}`).not.to.be.empty;
    return candidatas[candidatas.length - 1].id;
  }

  function autorizar(indice) {
    // Intervenção RF0042/RN0046: a autorização vem da ação administrativa e deve persistir após reload.
    return cy.then(() => {
      const id = ultimaTroca(indice);
      cy.visit('/admin/trocas');
      cy.get(`[data-cy="troca-admin"][data-id="${id}"] [data-cy="autorizar-troca"]`).click();
      cy.reload();
      cy.get(`[data-cy="troca-admin"][data-id="${id}"] [data-cy="troca-status"]`)
        .should('have.text', 'TROCA AUTORIZADA');
    });
  }

  function receber(indice, retornarEstoque) {
    // Intervenção RF0044/RF0045/RF0054: o recebimento registra explicitamente a decisão sobre reentrada.
    return cy.then(() => {
      const id = ultimaTroca(indice);
      cy.visit('/admin/trocas');
      cy.get(`[data-cy="troca-admin"][data-id="${id}"]`).within(() => {
        cy.get('[name="retornarEstoque"]').select(retornarEstoque ? 'true' : 'false');
        cy.get('[data-cy="receber-troca"]').click();
      });
      cy.reload();
      cy.get(`[data-cy="troca-admin"][data-id="${id}"] [data-cy="troca-status"]`).should('have.text', 'TROCADO');
    });
  }

  // Intervenção: crédito é conferido por solicitação e só pode existir depois do recebimento.
  function conferirCupom(indice, valor) {
    return cy.then(() => {
      const id = ultimaTroca(indice);
      cy.visit('/minhas-compras');
      cy.get(`[data-cy="troca-cliente"][data-id="${id}"]`).within(() => {
        cy.get('[data-cy="troca-status"]').should('have.text', 'TROCADO');
        cy.get('[data-cy="valor-cupom-troca"]').should('have.text', valor);
        cy.get('[data-cy="cupom-troca"]').invoke('text').then(codigo => {
          codigoCupom = codigo.trim();
          expect(codigoCupom).not.to.be.empty;
        });
      });
    });
  }

  function conferirCompra(status) {
    // Intervenção: a compra mantém seu snapshot e reflete o conjunto das trocas, sem criar outra transação.
    return cy.then(() => {
      cy.visit('/minhas-compras');
      cy.get(`[data-cy="compra-cliente"][data-id="${pedidoId}"] [data-cy="compra-status"]`).should('have.text', status);
      cy.visit(`/pedido/${pedidoId}`);
      cy.get('[data-cy="pedido-status"]').should('have.text', status);
      cy.get('[data-cy="pedido-total"]').should('have.text', '54.00');
      cy.get('[data-cy="pedido-item"]').should('have.length', 2);
      for (const [indice, quantidade] of [[0, 2], [1, 1]]) {
        cy.contains('[data-cy="pedido-item"]', livros[indice].titulo).find('td').eq(1)
          .should('have.text', String(quantidade));
      }
      cy.visit(`/clientes/${cliente.id}/transacoes`);
      cy.get('[data-cy="transacao"]').should('have.length', 1).and('contain', status);
    });
  }

  function conferirEstoque(quantidadeA = 18, quantidadeB = 19) {
    // Intervenção: distingue o recebimento físico opcional da emissão obrigatória do crédito da troca.
    return cy.then(() => {
      cy.visit('/livros');
      for (const [indice, quantidade] of [[0, quantidadeA], [1, quantidadeB]]) {
        cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"] [data-cy="estoque"]`)
          .should('have.text', String(quantidade));
      }
    });
  }

  // Intervenção: os POSTs diretos são usados somente para guardas ou reenvios de ações já representadas na interface.
  function reenviarCliente({ corpo = null, esperado = 302 } = {}) {
    return cy.then(() => cy.request({ method: 'POST', url: `/pedidos/${pedidoId}/trocas`,
      form: true, body: corpo || formulario, followRedirect: false, failOnStatusCode: false }))
      .then(resposta => {
        expect(resposta.status).to.eq(esperado);
        if (esperado === 302) cy.visit('/minhas-compras');
      });
  }

  function requisitarAdmin(indice, acao, { csrf = 'correto', esperado = 302, retornarEstoque = 'true' } = {}) {
    // Intervenção: token ausente/incorreto comprova a guarda mesmo quando não há botão disponível.
    return cy.then(() => {
      const corpo = { retornarEstoque };
      if (csrf !== 'ausente') corpo._csrf = csrf === 'invalido' ? `${adminCsrf}-invalido` : adminCsrf;
      return cy.request({ method: 'POST', url: `/admin/trocas/${ultimaTroca(indice)}/${acao}`,
        form: true, body: corpo, followRedirect: false, failOnStatusCode: false });
    }).then(resposta => {
      expect(resposta.status).to.eq(esperado);
      if (esperado === 302) cy.visit('/admin/trocas');
    });
  }

  function aplicarCodigo(codigo) {
    // Intervenção: utiliza o cupom efetivamente emitido, sem conhecer ou fabricar códigos previamente.
    cy.get('[data-cy="cupons-form"] input').clear().type(codigo);
    cy.get('[data-cy="cupons-form"] button').click();
  }

  // Intervenção RNF0012: autorização, aviso, recebimento, reentrada e cupom registram o administrador responsável.
  function conferirAuditoria(indice) {
    return cy.then(() => {
      const id = ultimaTroca(indice);
      cy.visit('/admin/operacoes');
      cy.get('[data-cy="log-compra"]').then(registros => {
        for (const operacao of ['AUTORIZAR_TROCA', 'NOTIFICAR_AUTORIZACAO_TROCA', 'RECEBER_TROCA',
          'REENTRADA_ESTOQUE_TROCA', 'GERAR_CUPOM_TROCA']) {
          const encontrados = [...registros].filter(registro => registro.querySelector('h2').textContent === operacao
            && registro.querySelector('p').textContent === id);
          expect(encontrados, `${operacao} uma vez para a troca`).to.have.length(1);
          expect(encontrados[0].textContent).to.contain('admin.hf').and.contain('Antes').and.contain('Depois');
        }
      });
      cy.get('body').should('not.contain', '4111111111111111').and('not.contain', 'Entrega@2026');
    });
  }

  beforeEach(() => {
    // Intervenção: cada cenário é reproduzível isoladamente; nenhum pedido, troca ou cupom é pré-carregado por API.
    sequencia++;
    livros = [];
    trocas = [];
    formulario = undefined;
    adminCsrf = undefined;
    codigoCupom = undefined;
    pedidoId = undefined;
    cy.cadastrarCliente().then(cadastrado => { cliente = cadastrado; });
    cadastrarLivro(0, 10);
    cadastrarLivro(1, 15);
    abrirCarrinho();
    criarPedido();
  });

  it('RF0041/RF0042/RF0044/RF0045/RF0054/RN0043/RN0046/RNF0012: troca parcial autoriza, notifica, recebe e gera cupom de doze reais', () => {
    entregar();
    solicitar(1);
    conferirCompra('ENTREGUE');
    cy.visit('/minhas-compras');
    cy.get('[data-cy="cupom-troca"]').should('not.exist');
    autorizar(0);
    cy.then(() => {
      cy.visit('/minhas-compras');
      cy.get(`[data-cy="notificacao-troca"][data-troca="${ultimaTroca(0)}"]`).should('have.length', 1);
      cy.get('[data-cy="cupom-troca"]').should('not.exist');
    });
    receber(0, true);
    conferirCupom(0, '12.00');
    conferirEstoque(19, 19);
    conferirCompra('ENTREGUE');
    conferirAuditoria(0);
    cy.screenshot('RF0041-RF0045-troca-parcial', { capture: 'viewport' });
  });

  it('RF0041-RF0045/RN0041/RN0043: troca total acompanha os dois itens e emite cupons separados sem incluir frete', () => {
    entregar();
    solicitar(2, 1);
    cy.then(() => expect(trocas).to.have.length(2));
    conferirCompra('EM TROCA');
    autorizar(0);
    autorizar(1);
    conferirCompra('TROCA AUTORIZADA');
    receber(0, true);
    receber(1, true);
    conferirCupom(0, '24.00');
    conferirCupom(1, '18.00');
    conferirCompra('TROCADO');
    conferirEstoque(20, 20);
    cy.visit('/minhas-compras');
    cy.get('[data-cy="cupom-troca"]').should('have.length', 2).then(cupons => {
      expect(new Set([...cupons].map(cupom => cupom.textContent.trim())).size).to.eq(2);
    });
  });

  it('RF0044/RF0045/RN0042: recebe diretamente EM TROCA sem reentrada e ainda emite o cupom devido', () => {
    entregar();
    solicitar(1);
    receber(0, false);
    conferirCupom(0, '12.00');
    conferirEstoque(18, 19);
    conferirCompra('ENTREGUE');
  });

  it('RN0041/RN0043/RF0054: solicitações parciais acumuladas respeitam o saldo e decisões de reentrada independentes', () => {
    entregar();
    solicitar(1);
    receber(0, true);
    conferirCupom(0, '12.00');
    solicitar(1);
    receber(0, false);
    conferirCupom(0, '12.00');
    conferirEstoque(19, 19);
    conferirCompra('ENTREGUE');
    prepararSolicitacao(1, 0, true);
    cy.get('[data-cy="confirmar-solicitacao-troca"]').click();
    cy.get('[data-cy="erro-troca"]').invoke('text').should('match', /quantidade|saldo|dispon[ií]vel|solicitad/i);
    cy.then(() => {
      cy.get(`[data-cy="troca-cliente"][data-pedido="${pedidoId}"]`).should('have.length', 2);
      cy.get('[data-cy="cupom-troca"]').should('have.length', 2);
    });
  });

  it('RF0041/RN0041: rejeita seleção vazia e quantidade superior à vendida também no servidor', () => {
    entregar();
    prepararSolicitacao(0, 0);
    cy.get('[data-cy="confirmar-solicitacao-troca"]').click();
    cy.get('[data-cy="erro-troca"]').invoke('text').should('match', /selecione|quantidade|item/i);
    prepararSolicitacao(3, 0, true);
    cy.get('[data-cy="confirmar-solicitacao-troca"]').click();
    cy.get('[data-cy="erro-troca"]').invoke('text').should('match', /quantidade|saldo|dispon[ií]vel/i);
    cy.get('[data-cy="troca-cliente"]').should('not.exist');
    conferirEstoque();
  });

  it('RF0041/RN0043: reenviar a mesma chave não duplica solicitação, unidades ou crédito', () => {
    entregar();
    solicitar(1);
    reenviarCliente();
    guardarTrocas();
    cy.then(() => expect(trocas).to.have.length(1));
    cy.get('[data-cy="troca-quantidade"]').should('have.text', '1');
    cy.get('[data-cy="cupom-troca"]').should('not.exist');
    conferirEstoque();
    conferirCompra('ENTREGUE');
  });

  it('RF0041/RN0041: pedidos em processamento, aprovados ou em transporte não aceitam solicitação', () => {
    for (const [acao, status] of [[null, 'EM PROCESSAMENTO'], ['validar-pagamento', 'APROVADA'], ['despachar-pedido', 'EM TRANSPORTE']]) {
      if (acao === 'validar-pagamento') entrarAdmin();
      if (acao) acaoPedido(acao, status);
      cy.then(() => {
        cy.visit('/minhas-compras');
        cy.get(`[data-cy="compra-cliente"][data-id="${pedidoId}"] [data-cy="solicitar-troca"]`).should('not.exist');
      });
      prepararGuardaEstado();
      reenviarCliente();
      cy.get('[data-cy="erro-troca"]').should('contain', 'ENTREGUE');
    }
    cy.get('[data-cy="troca-cliente"]').should('not.exist');
    conferirEstoque();
  });

  it('RF0041/RN0041: pedido reprovado preserva estoque e não permite trocar itens', () => {
    // Intervenção: o pedido sintético original é aprovado e despachado apenas nos outros casos.
    // Este caso cria uma segunda compra recusada, sem alterar o snapshot ou a venda preparada antes dela.
    abrirCarrinho();
    criarPedido('4000000000000002');
    entrarAdmin();
    acaoPedido('validar-pagamento', 'REPROVADA');
    cy.then(() => {
      cy.visit('/minhas-compras');
      cy.get(`[data-cy="compra-cliente"][data-id="${pedidoId}"] [data-cy="solicitar-troca"]`).should('not.exist');
    });
    prepararGuardaEstado();
    reenviarCliente();
    cy.get('[data-cy="erro-troca"]').should('contain', 'ENTREGUE');
    cy.get('[data-cy="troca-cliente"]').should('not.exist');
    conferirEstoque(20, 20);
  });

  it('RF0042/RF0044: consulta administrativa, autorização e recebimento exigem sessão e token válidos', () => {
    entregar();
    solicitar(1);
    cy.clearCookies();
    cy.request({ url: '/admin/trocas', failOnStatusCode: false }).its('status').should('eq', 403);
    for (const acao of ['autorizar', 'receber']) requisitarAdmin(0, acao, { csrf: 'ausente', esperado: 403 });
    entrarAdmin();
    for (const acao of ['autorizar', 'receber']) {
      requisitarAdmin(0, acao, { csrf: 'ausente', esperado: 403 });
      requisitarAdmin(0, acao, { csrf: 'invalido', esperado: 403 });
    }
    cy.visit('/admin/trocas');
    cy.then(() => cy.get(`[data-cy="troca-admin"][data-id="${ultimaTroca(0)}"]`).within(() => {
      cy.get('[data-cy="troca-status"]').should('have.text', 'EM TROCA');
      cy.get('[data-cy="cupom-troca"]').should('not.exist');
    }));
    conferirEstoque();
  });

  it('RF0044/RF0045/RF0054/RN0046: exige decisão de estoque e não duplica cupom, reentrada ou notificação no reenvio', () => {
    entregar();
    solicitar(1);
    autorizar(0);
    cy.visit('/admin/trocas');
    cy.then(() => cy.get(`[data-cy="troca-admin"][data-id="${ultimaTroca(0)}"]`).within(() => {
      cy.get('[name="retornarEstoque"]').should('have.value', '');
      cy.get('[data-cy="receber-troca"]').click();
      cy.get('[data-cy="troca-status"]').should('have.text', 'TROCA AUTORIZADA');
    }));
    receber(0, true);
    conferirCupom(0, '12.00');
    let primeiroCodigo;
    cy.then(() => { primeiroCodigo = codigoCupom; });
    requisitarAdmin(0, 'receber');
    requisitarAdmin(0, 'autorizar');
    conferirCupom(0, '12.00');
    cy.then(() => {
      expect(codigoCupom).to.eq(primeiroCodigo);
      cy.get(`[data-cy="notificacao-troca"][data-troca="${ultimaTroca(0)}"]`).should('have.length', 1);
      cy.get('[data-cy="cupom-troca"]').should('have.length', 1);
    });
    conferirEstoque(19, 19);
    conferirCompra('ENTREGUE');
  });

  it('RF0045/RF0037/RN0037: cupom recebido paga outra compra e não pode ser utilizado duas vezes', () => {
    entregar();
    solicitar(1);
    cy.get('[data-cy="cupom-troca"]').should('not.exist');
    receber(0, false);
    conferirCupom(0, '12.00');
    abrirCarrinho();
    adicionar(0, 1);
    adicionar(1, 1);
    iniciarCheckout();
    cy.then(() => aplicarCodigo(codigoCupom));
    cy.get('[data-cy="valor-cupons"]').should('have.text', '12.00');
    cy.get('[data-cy="restante"]').should('have.text', '28.00');
    adicionarCartao(28);
    cy.get('[data-cy="finalizar"]').click();
    cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
    abrirCarrinho();
    adicionar(0, 1);
    adicionar(1, 1);
    iniciarCheckout();
    cy.then(() => aplicarCodigo(codigoCupom));
    cy.get('[data-cy="erro-compra"]').invoke('text').should('match', /j[aá] utilizado|indispon[ií]vel/i);
  });

  it('RF0041/RN0041/RF0045: outro cliente não acessa a solicitação do dono nem usa seu cupom', () => {
    entregar();
    solicitar(1);
    receber(0, false);
    conferirCupom(0, '12.00');
    cy.cadastrarCliente().then(outroCliente => { abrirCarrinho(outroCliente); });
    // Intervenção: reenviar o formulário verdadeiro do dono não substitui a validação do contexto atual.
    reenviarCliente();
    cy.get('[data-cy="erro-troca"]').invoke('text').should('match', /cliente|pertence|n[aã]o encontr|acesso/i);
    cy.get('[data-cy="compra-cliente"]').should('not.exist');
    cy.get('[data-cy="troca-cliente"]').should('not.exist');
    adicionar(0, 1);
    adicionar(1, 1);
    iniciarCheckout();
    cy.then(() => {
      cy.get(`[data-cy="cupom-disponivel"][data-codigo="${codigoCupom}"]`).should('not.exist');
      aplicarCodigo(codigoCupom);
    });
    cy.get('[data-cy="erro-compra"]').invoke('text').should('match', /outro cliente|pertence/i);
    conferirEstoque();
  });
});
