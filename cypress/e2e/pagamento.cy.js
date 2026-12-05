// Intervenção: comprova RN0037/RN0038 e RF0053/RN0028 pela interface, após o pedido EM PROCESSAMENTO.
// Os números abaixo são cartões sintéticos do simulador e2e; não representam autorização financeira real.
describe('Validação do pagamento e baixa de estoque — DRS', () => {
  const aprovados = ['4111111111111111', '5555555555554444', '4012888888881881'];
  const recusado = '4000000000000002';
  const indisponivel = '4000000000009995';
  const marca = Date.now();
  let sequencia = 0;
  let cliente;
  let livros;
  let pedidoId;

  // Intervenção: cliente, livros e entradas são preparados pelas funcionalidades reais, sem API de carga.
  function cadastrarLivro(indice, custo) {
    const titulo = `Livro pagamento ${marca}-${sequencia}-${indice}`;
    cy.visit('/admin/livros');
    const campos = { titulo, autor: 'Autor pagamento', categorias: 'Literatura', ano: '2026',
      editora: 'Editora HF', edicao: '1', isbn: `${marca}${sequencia}${indice}`, paginas: '120',
      sinopse: 'Massa sintética da validação de pagamento e baixa em estoque.', altura: '20',
      largura: '15', profundidade: '2', peso: '0.5', codigoBarras: `${marca}${sequencia}${indice}` };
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

  // Intervenção: lê IDs apenas quando a fila do Cypress concluiu os cadastros anteriores.
  function adicionar(indice, quantidade = 1) {
    return cy.then(() => {
      cy.visit('/livros');
      cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"]`).within(() => {
        cy.get('[name="quantidade"]').clear().type(String(quantidade));
        cy.get('[data-cy="adicionar"]').click();
      });
    });
  }

  // Intervenção: duas linhas no carrinho e endereço do perfil dão totais determinísticos para os testes.
  function checkout(quantidadeA = 1) {
    adicionar(0, quantidadeA);
    adicionar(1);
    cy.get('[data-cy="iniciar-compra"]').click();
    // Intervenção RN0037: o guia visível deve corresponder aos cenários reais, sem exigir tentativa e erro do apresentador.
    cy.get('[data-cy="guia-pagamento-simulado"]').should('be.visible').within(() => {
      for (const numero of [...aprovados, recusado, indisponivel]) cy.contains('code', numero).should('be.visible');
      cy.contains('Saldo para cartões').should('be.visible');
      cy.contains('Não há cobrança real.').should('be.visible');
    });
    cy.get('[data-cy="endereco-perfil"] [name="enderecoId"] option').eq(1).invoke('val').then(id => {
      cy.get('[data-cy="endereco-perfil"] select').select(id);
      cy.get('[data-cy="endereco-perfil"] button').click();
    });
    // RF0034: A=12 e B=18; SP, frete=8+2×kg arredondado: total40 ou total54 com duas unidades de A.
    cy.get('[data-cy="total"]').should('have.text', quantidadeA === 2 ? '54.00' : '40.00');
  }

  // Intervenção: cada pagamento é inserido no checkout para também testar a cópia segura no pedido.
  function adicionarCartao(numero, valor) {
    cy.get('[data-cy="novo-cartao"] summary').click();
    cy.get('[data-cy="cartao-novo"]').within(() => {
      cy.get('[name="numero"]').type(numero, { log: false });
      cy.get('[name="nomeImpresso"]').type('Cliente sintético pagamento');
      cy.get('[name="bandeira"]').select(numero.startsWith('5') ? 'Mastercard' : 'Visa');
      cy.get('[name="codigoSeguranca"]').type('123', { log: false });
      cy.get('[name="valor"]').clear().type(String(valor));
      cy.get('button').click();
    });
  }

  // Intervenção: escolhe um cupom pré-carregado ainda disponível, sem depender da ordem de outras suítes.
  function aplicarCupom(valor) {
    cy.get('[data-cy="cupom-disponivel"]').then(lista => {
      const codigo = [...lista].map(elemento => elemento.getAttribute('data-codigo'))
        .find(disponivel => disponivel.startsWith(`DEMO-T${valor}-`));
      expect(codigo, `cupom de R$ ${valor} disponível; reinicie a base e2e se esgotada`).to.be.a('string');
      cy.get('[data-cy="cupons-form"] input').clear().type(codigo);
      cy.get('[data-cy="cupons-form"] button').click();
    });
  }

  // Intervenção: finalização ainda não valida pagamento nem baixa estoque, conforme RF0038 e RF0053.
  function finalizar() {
    cy.get('[data-cy="finalizar"]').click();
    cy.location('pathname').should('match', /^\/pedido\/\d+$/);
    cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
    cy.get('[data-cy="pedido-id"]').invoke('text').then(texto => {
      pedidoId = texto.trim();
      expect(pedidoId, 'pedido persistido').to.match(/^\d+$/);
    });
  }

  // Intervenção: consulta o saldo persistido dos dois livros para detectar baixas parciais ou duplicadas.
  function conferirEstoque(quantidadeA, quantidadeB) {
    return cy.then(() => {
      cy.visit('/livros');
      for (const [indice, esperado] of [[0, quantidadeA], [1, quantidadeB]]) {
        cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"] [data-cy="estoque"]`)
          .should('have.text', String(esperado));
      }
    });
  }

  // Intervenção: a transição é disparada na administração e confirmada novamente após recarregar a tela.
  function validarPelaInterface(status, mensagem) {
    return cy.then(() => {
      cy.visit('/admin/pedidos');
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"]`).within(() => {
        cy.get('[data-cy="status-validacao"]').should('have.text', 'EM PROCESSAMENTO');
        cy.get('[data-cy="validar-pagamento"]').click();
      });
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', status);
      cy.reload();
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"]`).within(() => {
        cy.get('[data-cy="status-validacao"]').should('have.text', status);
        if (mensagem) cy.get('[data-cy="mensagem-validacao"]').invoke('text').should('match', mensagem);
      });
    });
  }

  // Intervenção: o mesmo pedido deve ter seu histórico atualizado, sem duplicar a transação do cliente.
  function conferirHistorico(status) {
    return cy.then(() => {
      cy.visit(`/clientes/${cliente.id}/transacoes`);
      cy.contains('[data-cy="transacao"]', `Pedido #${pedidoId}`).should('contain', status);
      cy.get('[data-cy="transacao"]').should('have.length', 1);
      cy.visit(`/pedido/${pedidoId}`);
      cy.get('[data-cy="pedido-status"]').should('have.text', status);
    });
  }

  // Intervenção: reenvia apenas a operação já concluída para provar idempotência também no servidor.
  function reenviarValidacao(status, quantidadeA, quantidadeB) {
    cy.then(() => cy.request('POST', `/admin/pedidos/${pedidoId}/validar-pagamento`));
    conferirEstoque(quantidadeA, quantidadeB);
    conferirHistorico(status);
  }

  beforeEach(() => {
    // Intervenção: cenários independentes criam cliente e estoques próprios, permitindo execução isolada.
    sequencia++;
    livros = [];
    pedidoId = undefined;
    cy.cadastrarCliente().then(cadastrado => { cliente = cadastrado; });
    cadastrarLivro(0, 10);
    cadastrarLivro(1, 15);
    cy.then(() => {
      cy.visit('/livros');
      cy.get('[data-cy="selecionar-cliente"] select').select(cliente.id);
      cy.get('[data-cy="selecionar-cliente"] button').click();
      cy.get('[data-cy="cliente-compra"]').should('have.text', cliente.nome);
    });
  });

  it('RN0037/RN0038/RF0053/RN0028/RNF0012: aprovação baixa quantidades exatas uma única vez e registra auditoria', () => {
    checkout(2);
    adicionarCartao(aprovados[0], 54);
    finalizar();
    conferirEstoque(20, 20);
    validarPelaInterface('APROVADA');
    conferirEstoque(18, 19);
    conferirHistorico('APROVADA');
    reenviarValidacao('APROVADA', 18, 19);
    cy.visit('/admin/operacoes');
    cy.get('[data-cy="log-compra"]').then(registros => {
      const validacoes = [...registros].filter(registro =>
        registro.querySelector('h2').textContent === 'VALIDAR_PAGAMENTO'
        && registro.querySelector('p').textContent === pedidoId);
      expect(validacoes, 'uma validação efetiva, mesmo após reenvio').to.have.length(1);
      expect(validacoes[0].textContent).to.contain('APROVADA').and.contain('operador-local/');
      expect(validacoes[0].textContent).to.contain('Antes').and.contain('Depois');
    });
    cy.contains('[data-cy="log-compra"]', 'BAIXAR_ESTOQUE').should('contain', 'quantidade');
    for (const numero of [...aprovados, recusado, indisponivel]) cy.get('body').should('not.contain', numero);
    cy.screenshot('RF0053-pagamento-aprovado-estoque-auditoria', { capture: 'viewport' });
  });

  it('RN0037/RN0038/RF0053: cartão recusado reprova o pedido e preserva todo o estoque', () => {
    checkout();
    adicionarCartao(recusado, 40);
    finalizar();
    validarPelaInterface('REPROVADA');
    conferirEstoque(20, 20);
    conferirHistorico('REPROVADA');
    reenviarValidacao('REPROVADA', 20, 20);
  });

  it('RN0037/RN0038/RN0034/RF0053: dois cartões com uma recusa não produzem aprovação ou baixa parcial', () => {
    checkout();
    adicionarCartao(aprovados[0], 20);
    adicionarCartao(recusado, 20);
    finalizar();
    validarPelaInterface('REPROVADA');
    conferirEstoque(20, 20);
    conferirHistorico('REPROVADA');
  });

  it('RN0037/RN0038/RN0034/RF0053: dois cartões autorizados aprovam a compra e baixam os dois livros', () => {
    checkout();
    adicionarCartao(aprovados[0], 20);
    adicionarCartao(aprovados[1], 20);
    finalizar();
    validarPelaInterface('APROVADA');
    conferirEstoque(19, 19);
    conferirHistorico('APROVADA');
  });

  // Entrega final: 54 - 20 = 34, distribuídos entre três cartões diferentes divulgados na tela.
  it('Entrega final/RN0037/RN0038/RF0053: três cartões distintos e cupom aprovam sem duplicar baixa', () => {
    checkout(2);aplicarCupom(20);
    cy.get('[data-cy="restante"]').should('have.text','34.00');
    adicionarCartao(aprovados[0],10);adicionarCartao(aprovados[1],10);adicionarCartao(aprovados[2],14);
    cy.get('[data-cy="pagamento"]').should('have.length',3);
    finalizar();conferirEstoque(20,20);validarPelaInterface('APROVADA');
    conferirEstoque(18,19);conferirHistorico('APROVADA');reenviarValidacao('APROVADA',18,19);
  });

  // RN0034/RN0035: saldo 34 não autoriza cartão de 9; corrige a divisão e conclui o mesmo checkout.
  it('Entrega final/RN0034/RN0035: recusa cartão de nove com cupom e permite corrigir os três valores', () => {
    checkout(2);aplicarCupom(20);
    adicionarCartao(aprovados[0],9);adicionarCartao(aprovados[1],10);adicionarCartao(aprovados[2],15);
    cy.get('[data-cy="finalizar"]').click();
    cy.location('pathname').should('eq','/checkout');
    cy.get('[data-cy="erro-compra"]').should('contain','Cada cartão deve pagar ao menos R$ 10,00');
    cy.get('[data-cy="restante"]').should('have.text','34.00');
    cy.get('[data-cy="pagamento"]').should('have.length',3);
    for(let i=0;i<3;i++)cy.get('[data-cy="pagamento"] button').first().click();
    adicionarCartao(aprovados[0],10);adicionarCartao(aprovados[1],10);adicionarCartao(aprovados[2],14);
    finalizar();validarPelaInterface('APROVADA');conferirEstoque(18,19);
  });

  it('RN0037/RN0038/RF0053: indisponibilidade da operadora mantém EM PROCESSAMENTO e não baixa estoque', () => {
    checkout();
    adicionarCartao(indisponivel, 40);
    finalizar();
    validarPelaInterface('EM PROCESSAMENTO', /indispon[ií]vel|sem retorno/i);
    conferirEstoque(20, 20);
    conferirHistorico('EM PROCESSAMENTO');
  });

  it('RN0035/RN0037/RN0038/RF0053: cupom integral e cartão de cinco reais podem aprovar e baixar estoque', () => {
    checkout();
    aplicarCupom(35);
    cy.get('[data-cy="restante"]').should('have.text', '5.00');
    adicionarCartao(aprovados[0], 5);
    finalizar();
    validarPelaInterface('APROVADA');
    conferirEstoque(19, 19);
    conferirHistorico('APROVADA');
  });

  it('RN0036/RN0037/RN0038/RF0053: compra só com cupom libera o crédito da diferença após a aprovação', () => {
    let codigoDiferenca;
    checkout();
    aplicarCupom(50);
    finalizar();
    cy.get('[data-cy="diferenca-cupom"]').should('have.text', '10.00');
    cy.get('[data-cy="cupom-gerado"]').invoke('text').then(texto => { codigoDiferenca = texto.trim(); });
    conferirEstoque(20, 20);
    // Intervenção RN0036: o crédito gerado ainda não pode financiar outra compra em processamento.
    // Intervenção: seleciona novamente o cliente para abrir outro carrinho após a finalização do primeiro.
    cy.then(() => {
      cy.visit('/livros');
      cy.get('[data-cy="selecionar-cliente"] select').select(cliente.id);
      cy.get('[data-cy="selecionar-cliente"] button').click();
    });
    checkout();
    cy.get('[data-cy="cupom-disponivel"]').then(lista => {
      expect([...lista].map(cupom => cupom.getAttribute('data-codigo'))).not.to.include(codigoDiferenca);
    });
    validarPelaInterface('APROVADA');
    conferirEstoque(19, 19);
    conferirHistorico('APROVADA');
    cy.visit('/checkout');
    cy.get('[data-cy="cupom-disponivel"]').then(lista => {
      expect([...lista].map(cupom => cupom.getAttribute('data-codigo'))).to.include(codigoDiferenca);
    });
    reenviarValidacao('APROVADA', 19, 19);
    cy.then(() => {
      cy.visit('/checkout');
      cy.get(`[data-cy="cupom-disponivel"][data-codigo="${codigoDiferenca}"]`).should('have.length', 1);
    });
  });
});
