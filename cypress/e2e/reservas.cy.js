// Intervenção RN0032/RN0044/RN0045/RNF0042: exercita reservas reais, sem debitar estoque na inclusão.
// Execute o servidor com -Testes -Reservas e esta suíte com npm run test:e2e:reservas.
// O endpoint exclusivo de testes avança o Clock do servidor; não altera itens, reservas ou estoque.
describe('Reservas, aviso e expiração do carrinho — DRS', () => {
  const marca = Date.now();
  let sequencia = 0;
  let clientes;
  let livros;
  let sessoes;
  let prazos;
  let pedidoId;
  let cupomUtilizado;
  let cupomDiferenca;

  // Intervenção: livros e entradas independentes são cadastrados pelas telas administrativas existentes.
  function cadastrarLivro(indice, custo) {
    const titulo = `Livro reserva ${marca}-${sequencia}-${indice}`;
    cy.visit('/admin/livros');
    const campos = { titulo, autor: 'Autor reserva', categorias: 'Literatura', ano: '2026',
      editora: 'Editora HF', edicao: '1', isbn: `${marca}${sequencia}${indice}`, paginas: '120',
      sinopse: 'Massa sintética para testar bloqueio e liberação de unidades.', altura: '20',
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

  // Intervenção: cada pessoa inicia seu carrinho pela seleção de cliente da interface.
  function abrirCarrinho(indice = 0) {
    return cy.then(() => {
      cy.visit('/livros');
      cy.get('[data-cy="selecionar-cliente"] select').select(clientes[indice].id);
      cy.get('[data-cy="selecionar-cliente"] button').click();
      cy.get('[data-cy="cliente-compra"]').should('have.text', clientes[indice].nome);
    });
  }

  // Intervenção: a exceção HTML é aplicada apenas ao cenário que comprova também a guarda do servidor.
  function adicionar(indice, quantidade = 1, ignorarLimites = false) {
    return cy.then(() => {
      cy.visit('/livros');
      cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"]`).within(() => {
        cy.get('[name="quantidade"]').clear().type(String(quantidade));
        if (ignorarLimites) cy.get('form').invoke('attr', 'novalidate', 'novalidate');
        cy.get('[data-cy="adicionar"]').click();
      });
    });
  }

  // Intervenção: a edição ajusta a própria reserva, mas não reinicia o prazo do último ADD.
  function alterarQuantidade(indice, quantidade) {
    return cy.then(() => {
      cy.visit('/carrinho');
      cy.get(`[data-cy="item-carrinho"][data-livro="${livros[indice].id}"]`).within(() => {
        cy.get('[name="quantidade"]').clear().type(String(quantidade));
        cy.get('[data-cy="alterar-quantidade"]').click();
      });
    });
  }

  // Intervenção: o teste conserva apenas o cookie público da sessão, sem acesso ao conteúdo do servidor.
  function guardarSessao(nome) {
    cy.getCookies().then(cookies => {
      const sessao = cookies.find(cookie => cookie.name === 'JSESSIONID');
      expect(sessao, `sessão HTTP ${nome}`).to.exist;
      sessoes[nome] = sessao;
    });
  }

  // Intervenção: alterna dois navegadores lógicos para comprovar concorrência entre clientes distintos.
  function restaurarSessao(nome) {
    cy.clearCookies();
    return cy.then(() => {
      const sessao = sessoes[nome];
      expect(sessao, `sessão ${nome} previamente guardada`).to.exist;
      const opcoes = { domain: sessao.domain, path: sessao.path, httpOnly: sessao.httpOnly,
        secure: sessao.secure, sameSite: sessao.sameSite, log: false };
      if (sessao.expiry) opcoes.expiry = sessao.expiry;
      cy.setCookie(sessao.name, sessao.value, opcoes);
    });
  }

  // Intervenção: o segundo cliente recebe outra sessão e cria seus próprios itens somente pela UI.
  function abrirSessaoB() {
    guardarSessao('A');
    cy.clearCookies();
    abrirCarrinho(1);
    guardarSessao('B');
  }

  // Intervenção: cruza fronteiras temporais no Clock real dos serviços, sem usar cy.clock no navegador.
  function avancar(segundos) {
    cy.request('POST', '/__testes/relogio/avancar', { segundos }).its('status').should('eq', 200);
  }

  // Intervenção: registra o carimbo ISO persistido para comparar renovação ou preservação do vencimento.
  function guardarPrazo(nome) {
    cy.get('[data-cy="prazo-reserva"]').invoke('attr', 'data-vencimento').then(prazo => {
      expect(prazo, 'vencimento ISO da reserva').to.be.a('string').and.not.be.empty;
      expect(Number.isFinite(Date.parse(prazo)), 'vencimento interpretável').to.eq(true);
      prazos[nome] = prazo;
    });
  }

  function conferirPrazo(nome) {
    // Intervenção: a comparação usa o valor já lido na fila, sem capturar variável ainda indefinida.
    cy.then(() => cy.get('[data-cy="prazo-reserva"]').should('have.attr', 'data-vencimento', prazos[nome]));
  }

  // Intervenção: separa o estoque físico do saldo disponível e do total bloqueado em reservas vigentes.
  function conferirSaldos(indice, fisico, disponivel, reservado) {
    return cy.then(() => {
      cy.visit('/livros');
      cy.get(`[data-cy="livro"][data-id="${livros[indice].id}"]`).within(() => {
        cy.get('[data-cy="estoque"]').should('have.text', String(fisico));
        cy.get('[data-cy="disponivel"]').should('have.text', String(disponivel));
        cy.get('[data-cy="reservado"]').should('have.text', String(reservado));
      });
    });
  }

  // Intervenção: após expirar, os livros permanecem como registros retirados, sem unidades compráveis.
  function conferirRetirados() {
    cy.visit('/carrinho');
    cy.get('[data-cy="item-carrinho"]').should('not.exist');
    cy.get('[data-cy="item-retirado"]').should('have.length', 2);
    cy.then(() => {
      for (const livro of livros) {
        cy.get(`[data-cy="item-retirado"][data-livro="${livro.id}"]`).should('contain', livro.titulo);
      }
    });
    cy.get('[data-cy="aviso-reserva"]').invoke('text').should('match', /expir|retirad|prazo/i);
    cy.get('[data-cy="iniciar-compra"]').should('be.disabled');
  }

  // Intervenção: escolhe cupom de troca pré-carregado ainda disponível, sem inserir dados por API.
  function aplicarCupom(valor) {
    cy.get('[data-cy="cupom-disponivel"]').then(lista => {
      cupomUtilizado = [...lista].map(cupom => cupom.getAttribute('data-codigo'))
        .find(codigo => codigo.startsWith(`DEMO-T${valor}-`));
      expect(cupomUtilizado, `cupom sintético de ${valor} disponível`).to.be.a('string');
      cy.get('[data-cy="cupons-form"] input').clear().type(cupomUtilizado);
      cy.get('[data-cy="cupons-form"] button').click();
    });
  }

  // Intervenção: checkout preserva as reservas existentes e o prazo, sem adicionar itens escondidos.
  function prepararPagamento(numero = '4111111111111111', valor = 54, cupom = null) {
    cy.visit('/carrinho');
    cy.get('[data-cy="iniciar-compra"]').click();
    cy.get('[data-cy="endereco-perfil"] [name="enderecoId"] option').eq(1).invoke('val').then(id => {
      cy.get('[data-cy="endereco-perfil"] select').select(id);
      cy.get('[data-cy="endereco-perfil"] button').click();
    });
    if (cupom !== null) aplicarCupom(cupom);
    if (valor > 0) {
      cy.get('[data-cy="novo-cartao"] summary').click();
      cy.get('[data-cy="cartao-novo"]').within(() => {
        cy.get('[name="numero"]').type(numero, { log: false });
        cy.get('[name="nomeImpresso"]').type('Cliente sintético reserva');
        cy.get('[name="bandeira"]').select('Visa');
        cy.get('[name="codigoSeguranca"]').type('123', { log: false });
        cy.get('[name="valor"]').clear().type(String(valor));
        cy.get('button').click();
      });
    }
  }

  // Intervenção: o pedido guarda um snapshot próprio; sua criação não transforma reserva em baixa física.
  function finalizar() {
    cy.get('[data-cy="finalizar"]').click();
    cy.location('pathname').should('match', /^\/pedido\/\d+$/);
    cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
    cy.get('[data-cy="pedido-id"]').invoke('text').then(texto => { pedidoId = texto.trim(); });
  }

  // Intervenção: inclusive os reenvios usam o botão do pedido, permitindo comprovar a idempotência pela UI.
  function validar(status) {
    return cy.then(() => {
      cy.visit('/admin/pedidos');
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="validar-pagamento"]`).click();
      cy.get(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="status-validacao"]`)
        .should('have.text', status);
    });
  }

  before(() => {
    // Intervenção: falha com orientação explícita quando o relógio isolado não foi habilitado no servidor.
    cy.request({ url: '/__testes/relogio', failOnStatusCode: false }).then(resposta => {
      expect(resposta.status, 'inicie scripts/iniciar-clientes.ps1 -Testes -Reservas').to.eq(200);
    });
  });

  beforeEach(() => {
    // Intervenção: o Clock não precisa voltar no tempo; cada cenário recebe dados e carrinhos novos.
    sequencia++;
    clientes = [];
    livros = [];
    sessoes = {};
    prazos = {};
    pedidoId = undefined;
    cupomUtilizado = undefined;
    cupomDiferenca = undefined;
    cy.cadastrarCliente().then(cliente => { clientes[0] = cliente; });
    cy.cadastrarCliente().then(cliente => { clientes[1] = cliente; });
    cadastrarLivro(0, 10);
    cadastrarLivro(1, 15);
    abrirCarrinho();
  });

  it('RN0031/RN0044: bloqueia unidades entre duas sessões e rejeita quantidade superior ao saldo livre', () => {
    adicionar(0, 2);
    conferirSaldos(0, 20, 18, 2);
    abrirSessaoB();
    adicionar(0, 19, true);
    cy.get('[data-cy="erro-compra"]').invoke('text').should('match', /estoque|dispon[ií]vel|reservad/i);
    conferirSaldos(0, 20, 18, 2);
    adicionar(0, 18);
    conferirSaldos(0, 20, 0, 20);
    restaurarSessao('A');
    cy.visit('/carrinho');
    cy.then(() => cy.get(`[data-livro="${livros[0].id}"] [name="quantidade"]`).should('have.value', '2'));
    conferirSaldos(0, 20, 0, 20);
  });

  it('RF0031/RF0032/RN0044: diminuir quantidade e remover item liberam apenas a reserva, sem alterar o físico', () => {
    adicionar(0, 8);
    conferirSaldos(0, 20, 12, 8);
    alterarQuantidade(0, 3);
    conferirSaldos(0, 20, 17, 3);
    cy.visit('/carrinho');
    cy.then(() => cy.get(`[data-livro="${livros[0].id}"] [data-cy="remover-item"]`).click());
    conferirSaldos(0, 20, 20, 0);
    cy.visit('/carrinho');
    cy.get('[data-cy="item-carrinho"]').should('not.exist');
  });

  it('RN0044: somente a última adição renova o prazo de todos os itens; editar e navegar não renovam', () => {
    adicionar(0, 2);
    guardarPrazo('inicial');
    avancar(600);
    adicionar(1, 1);
    guardarPrazo('renovado');
    cy.then(() => expect(Date.parse(prazos.renovado) - Date.parse(prazos.inicial)).to.eq(600000));
    cy.get('[data-cy="item-carrinho"]').should('have.length', 2);
    avancar(600);
    alterarQuantidade(0, 3);
    conferirPrazo('renovado');
    cy.visit('/livros');
    cy.visit('/carrinho');
    conferirPrazo('renovado');
    conferirSaldos(0, 20, 17, 3);
    conferirSaldos(1, 20, 19, 1);
  });

  it('RNF0042/RN0044: avisa exatamente cinco minutos antes do vencimento e mantém os itens ativos', () => {
    adicionar(0, 2);
    adicionar(1, 1);
    avancar(1499);
    cy.visit('/carrinho');
    // Intervenção: o aviso ainda está oculto; seu elemento serve à atualização automática quando a janela de cinco minutos começar.
    cy.get('[data-cy="aviso-reserva"]').should('not.be.visible');
    cy.get('[data-cy="item-carrinho"]').should('have.length', 2);
    avancar(1);
    cy.reload();
    cy.get('[data-cy="aviso-reserva"]').invoke('text').should('match', /5|cinco/i);
    cy.get('[data-cy="tempo-reserva"]').invoke('text').should('match', /5|05/);
    cy.get('[data-cy="item-carrinho"]').should('have.length', 2);
    conferirSaldos(0, 20, 18, 2);
  });

  it('RN0045: na fronteira de trinta minutos remove todas as unidades, mantém a listagem e bloqueia a compra', () => {
    adicionar(0, 2);
    adicionar(1, 3);
    avancar(1799);
    cy.visit('/carrinho');
    cy.get('[data-cy="item-carrinho"]').should('have.length', 2);
    avancar(1);
    conferirRetirados();
    conferirSaldos(0, 20, 20, 0);
    conferirSaldos(1, 20, 20, 0);
  });

  it('RN0044/RN0045: readicionar um livro retirado cria nova reserva e volta a permitir a compra', () => {
    adicionar(0, 2);
    adicionar(1, 1);
    guardarPrazo('inicial');
    avancar(1800);
    conferirRetirados();
    adicionar(0, 1);
    guardarPrazo('novo');
    cy.then(() => expect(Date.parse(prazos.novo) - Date.parse(prazos.inicial)).to.eq(1800000));
    cy.get('[data-cy="item-carrinho"]').should('have.length', 1);
    cy.then(() => {
      cy.get(`[data-cy="item-carrinho"][data-livro="${livros[0].id}"] [name="quantidade"]`).should('have.value', '1');
      cy.get(`[data-cy="item-retirado"][data-livro="${livros[1].id}"]`).should('exist');
    });
    cy.get('[data-cy="iniciar-compra"]').should('not.be.disabled');
    cy.get('[data-cy="iniciar-compra"]').click();
    cy.location('pathname').should('eq', '/checkout');
    conferirSaldos(0, 20, 19, 1);
    conferirSaldos(1, 20, 20, 0);
  });

  it('RN0045: outra sessão recupera o saldo expirado sem depender de o dono voltar ao carrinho', () => {
    adicionar(0, 20);
    abrirSessaoB();
    conferirSaldos(0, 20, 0, 20);
    avancar(1800);
    // Intervenção: a primeira consulta após o avanço é feita por B; A continua sem nenhuma navegação.
    conferirSaldos(0, 20, 20, 0);
    adicionar(0, 20);
    conferirSaldos(0, 20, 0, 20);
    restaurarSessao('A');
    cy.visit('/carrinho');
    cy.get('[data-cy="item-carrinho"]').should('not.exist');
    cy.then(() => cy.get(`[data-cy="item-retirado"][data-livro="${livros[0].id}"]`).should('exist'));
    conferirSaldos(0, 20, 0, 20);
  });

  it('RN0044/RN0045/RF0053: pedido pendente conserva o prazo e a aprovação converte a reserva em uma única baixa', () => {
    adicionar(0, 2);
    adicionar(1, 1);
    guardarPrazo('original');
    avancar(600);
    prepararPagamento();
    conferirPrazo('original');
    finalizar();
    conferirSaldos(0, 20, 18, 2);
    conferirSaldos(1, 20, 19, 1);
    // Intervenção: aprova um segundo antes do prazo original, e não trinta minutos após finalizar.
    avancar(1199);
    validar('APROVADA');
    conferirSaldos(0, 18, 18, 0);
    conferirSaldos(1, 19, 19, 0);
    validar('APROVADA');
    conferirSaldos(0, 18, 18, 0);
    conferirSaldos(1, 19, 19, 0);
    cy.then(() => {
      cy.visit(`/clientes/${clientes[0].id}/transacoes`);
      cy.get('[data-cy="transacao"]').should('have.length', 1).and('contain', 'APROVADA');
    });
  });

  it('RN0028/RN0038/RN0044: reprovação libera bloqueios e cupom próprio uma única vez, mantendo todo o estoque', () => {
    adicionar(0, 2);
    adicionar(1, 1);
    prepararPagamento('4000000000000002', 19, 35);
    finalizar();
    conferirSaldos(0, 20, 18, 2);
    validar('REPROVADA');
    validar('REPROVADA');
    conferirSaldos(0, 20, 20, 0);
    conferirSaldos(1, 20, 20, 0);
    abrirCarrinho();
    adicionar(0, 1);
    adicionar(1, 1);
    prepararPagamento('4111111111111111', 0);
    cy.then(() => cy.get(`[data-cy="cupom-disponivel"][data-codigo="${cupomUtilizado}"]`).should('have.length', 1));
  });

  it('RN0045/RN0036/RF0038: expiração de pedido pendente preserva o snapshot, impede aprovação e devolve só o cupom original', () => {
    adicionar(0, 1);
    adicionar(1, 1);
    prepararPagamento('4111111111111111', 0, 50);
    finalizar();
    cy.get('[data-cy="pedido-total"]').should('have.text', '40.00');
    cy.get('[data-cy="diferenca-cupom"]').should('have.text', '10.00');
    cy.get('[data-cy="cupom-gerado"]').invoke('text').then(codigo => { cupomDiferenca = codigo.trim(); });
    avancar(1800);
    conferirSaldos(0, 20, 20, 0);
    conferirSaldos(1, 20, 20, 0);
    validar('EM PROCESSAMENTO');
    cy.then(() => cy.get('body').then(corpo => {
      const mensagem = corpo.find(`[data-cy="pedido-admin"][data-id="${pedidoId}"] [data-cy="mensagem-validacao"]`).text()
        + corpo.find('[data-cy="erro-pagamento"]').text();
      expect(mensagem, 'aprovação tardia impedida').to.match(/expir|prazo|reserva/i);
    }));
    cy.then(() => {
      cy.visit(`/pedido/${pedidoId}`);
      cy.get('[data-cy="pedido-status"]').should('have.text', 'EM PROCESSAMENTO');
      cy.get('[data-cy="pedido-item"]').should('have.length', 2);
      cy.get('[data-cy="pedido-total"]').should('have.text', '40.00');
      for (const livro of livros) {
        cy.contains('[data-cy="pedido-item"]', livro.titulo).find('td').eq(1).should('have.text', '1');
      }
    });
    abrirCarrinho();
    adicionar(0, 1);
    adicionar(1, 1);
    prepararPagamento('4111111111111111', 0);
    cy.then(() => {
      cy.get(`[data-cy="cupom-disponivel"][data-codigo="${cupomUtilizado}"]`).should('have.length', 1);
      cy.get(`[data-cy="cupom-disponivel"][data-codigo="${cupomDiferenca}"]`).should('not.exist');
      cy.get('[data-cy="cupons-form"] input').clear().type(cupomUtilizado);
      cy.get('[data-cy="cupons-form"] button').click();
    });
    cy.get('[data-cy="valor-cupons"]').should('have.text', '50.00');
    cy.get('[data-cy="restante"]').should('have.text', '0.00');
  });
});
