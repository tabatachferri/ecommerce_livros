// Entrega de 21/09: cada título explicita o requisito comprovado por ações reais de interface.
describe('CRUD de Cliente conforme DRS', () => {
  it('RF0021/RF0022/RF0023/RF0024/RNF0035: cadastrar, consultar, alterar e inativar preservando código e dados', () => {
    // Intervenção: o botão é "Acessar"; seleciona a rota de cadastro em vez do título do cartão.
    cy.visit('/admin'); cy.get('a[href="/cadastro"]').click(); cy.location('pathname').should('eq', '/cadastro');
    cy.cadastrarCliente().then(c => {
      cy.linhaCliente(c.id).find('summary').click();
      cy.linhaCliente(c.id).find('[data-cy="cpf"]').should('have.text', c.cpf);
      cy.linhaCliente(c.id).find('[data-cy="editar"]').click();
      cy.get('[name="nome"]').clear().type(`${c.nome} alterado`);
      cy.get('[data-cy="salvar"]').click(); cy.get('[data-cy="sucesso"]').should('contain', 'alterado');
      cy.linhaCliente(c.id).find('summary').click();
      cy.linhaCliente(c.id).find('[data-cy="email"]').should('have.text', c.email);
      cy.linhaCliente(c.id).find('[data-cy="inativar"]').click();
      cy.linhaCliente(c.id).find('[data-cy="status"]').should('have.text', 'Inativo');
      cy.linhaCliente(c.id).find('[data-cy="nome"]').should('have.text', `${c.nome} alterado`);
      cy.linhaCliente(c.id).find('summary').click();
      cy.linhaCliente(c.id).find('[data-cy="editar"]').click();
      cy.get('[name="nome"]').clear().type(`${c.nome} inativo editado`); cy.get('[data-cy="salvar"]').click();
      cy.linhaCliente(c.id).find('[data-cy="status"]').should('have.text', 'Inativo');
      cy.linhaCliente(c.id).find('summary').click(); cy.linhaCliente(c.id).find('[data-cy="ativar"]').click();
      cy.linhaCliente(c.id).find('[data-cy="status"]').should('have.text', 'Ativo');
      cy.screenshot('RF0021-RF0024-crud-concluido');
    });
  });

  it('RF0024: filtros isolados e combinados por pessoa, endereço, código e status', () => {
    cy.cadastrarCliente().then(c => {
      cy.get('[data-cy="filtros"] summary').click(); cy.get('#f-cpf').type(c.cpf); cy.get('[data-cy="consultar"]').click();
      cy.get('[data-cy="cliente"]').should('have.length', 1);
      cy.get('[data-cy="filtros"] summary').click(); cy.get('#f-nome').type(c.nome); cy.get('#f-cidade').type('Mogi'); cy.get('#f-ativo').select('true'); cy.get('[data-cy="consultar"]').click();
      cy.get('[data-cy="cliente"]').should('have.length', 1);
      cy.get('[data-cy="filtros"] summary').click(); cy.get('#f-email').type('outro@exemplo.com'); cy.get('[data-cy="consultar"]').click();
      cy.get('[data-cy="vazio"]').should('be.visible'); cy.get('[data-cy="cliente"]').should('not.exist');
      cy.visit('/clientes'); cy.get('[data-cy="filtros"] summary').click(); cy.get('#f-id').type(c.id); cy.get('[data-cy="consultar"]').click();
      cy.get('[data-cy="cliente"]').should('have.length', 1);
    });
  });

  // Cadastro: novos controles e campos opcionais são exercitados pela interface real.
  it('Cadastro: tipo de telefone e endereços adicionais são facultativos', () => {
    cy.dadosCliente().then(dados => {
      cy.visit('/cadastro');cy.preencherCliente({...dados,tipoTelefone:''});
      cy.get('[name="genero"]').should('match','select');
      cy.get('[name="endereco.tipoResidencia"]').should('match','select');
      cy.get('[name="endereco.tipoLogradouro"]').should('match','select');
      cy.get('#enderecoCobranca').should('be.disabled').and('not.be.visible');
      cy.get('#enderecoEntrega').should('be.disabled').and('not.be.visible');
      cy.get('[data-cy="salvar"]').click();cy.get('[data-cy="sucesso"]').should('contain','Cliente cadastrado');
    });
  });
  it('Cadastro: trocar estado atualiza cidades e limpa a seleção anterior', () => {
    cy.visit('/cadastro');cy.get('[name="endereco.estado"]').select('SP');
    cy.get('[name="endereco.cidade"]').select('Mogi das Cruzes');
    cy.get('[name="endereco.estado"]').select('RJ');
    cy.get('[name="endereco.cidade"]').should('have.value','').find('option').should('contain','Rio de Janeiro');
    cy.get('[name="endereco.cidade"]').find('option[value="Mogi das Cruzes"]').should('not.exist');
  });
  it('Cadastro: adicional marcado vazio é rejeitado e desmarcado permite cadastrar', () => {
    cy.dadosCliente().then(dados => {
      cy.visit('/cadastro');cy.preencherCliente(dados);cy.get('[name="usarOutraCobranca"]').check();
      cy.get('#enderecoCobranca').should('be.visible').and('not.be.disabled');
      cy.enviarSemHtml();cy.get('[data-cy="erros"]').should('be.visible');
      cy.get('[name="usarOutraCobranca"]').uncheck();
      cy.get('[name="senha"]').type(dados.senha,{log:false});cy.get('[name="confirmacaoSenha"]').type(dados.senha,{log:false});
      cy.get('[data-cy="salvar"]').click();cy.get('[data-cy="sucesso"]').should('contain','Cliente cadastrado');
    });
  });
  // RN0026/RN0023: testa cada campo obrigatório vazio, sem confiar só no atributo required.
  const obrigatorios = ['nome','genero','dataNascimento','cpf','email','ddd','telefone',
    'endereco.tipoResidencia','endereco.tipoLogradouro','endereco.logradouro','endereco.numero',
    'endereco.bairro','endereco.cep','endereco.cidade','endereco.estado','endereco.pais'];
  obrigatorios.forEach(campo => {
    it(`RN0026/RN0023: impede cadastro sem ${campo}`, () => {
      cy.dadosCliente().then(dados => {
        cy.visit('/cadastro'); cy.preencherCliente({ ...dados, [campo]: '' }); cy.enviarSemHtml();
        cy.get('[data-cy="erros"]').should('be.visible'); cy.get('[name="nome"]').should('have.value', campo === 'nome' ? '' : dados.nome);
        cy.visit('/clientes'); cy.contains('[data-cy="cliente"]', dados.nome).should('not.exist');
      });
    });
  });

  const invalidos = [['cpf','11111111111','CPF inválido'],['email','email-invalido','E-mail inválido'],
    ['ddd','1','DDD'],['telefone','12','Telefone'],['dataNascimento','2099-01-01','passado'],['endereco.cep','123','CEP']];
  invalidos.forEach(([campo, valor, mensagem]) => {
    it(`RN0026/RN0023: rejeita formato inválido em ${campo}`, () => {
      cy.dadosCliente().then(dados => {
        cy.visit('/cadastro'); cy.preencherCliente({ ...dados, [campo]: valor }); cy.enviarSemHtml();
        cy.get('[data-cy="erros"]').should('contain', mensagem);
      });
    });
  });

  ['Abc@1','somente@minuscula','SOMENTE@MAIUSCULA','SemEspecial2026'].forEach(senha => {
    it(`RNF0031: rejeita senha fraca ${senha}`, () => {
      cy.dadosCliente().then(dados => {
        cy.visit('/cadastro'); cy.preencherCliente({ ...dados, senha, confirmacaoSenha: senha }); cy.enviarSemHtml();
        cy.get('[data-cy="erros"]').should('contain', 'RNF0031'); cy.get('[name="senha"]').should('have.value', '');
      });
    });
  });

  it('RNF0032: rejeita confirmação de senha diferente', () => {
    cy.dadosCliente().then(dados => { cy.visit('/cadastro'); cy.preencherCliente({ ...dados, confirmacaoSenha: 'Diferente@2026' }); cy.enviarSemHtml(); cy.get('[data-cy="erros"]').should('contain', 'RNF0032'); });
  });

  ['cobranca','entrega','residencial'].forEach(finalidade => {
    it(`RN0021/RN0022/RN0026: exige endereço inicial de ${finalidade}`, () => {
      cy.dadosCliente().then(dados => {
        cy.visit('/cadastro'); cy.preencherCliente(dados); /* Cadastro: campos padrão são ocultos; adultera o POST para verificar a regra no servidor. */ cy.get(`[name="endereco.${finalidade}"]`).invoke('val','false'); cy.enviarSemHtml();
        cy.get('[data-cy="erros"]').should('be.visible');
      });
    });
  });

  it('RF0021: não permite CPF ou e-mail duplicado', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit('/cadastro'); cy.preencherCliente(c); cy.enviarSemHtml();
      cy.get('[data-cy="erros"]').should('contain', 'CPF já cadastrado').and('contain', 'E-mail já cadastrado');
    });
  });

  it('RF0022: alteração inválida não modifica o cadastro persistido', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit(`/clientes/editar/${c.id}`); cy.get('[name="email"]').clear().type('invalido'); cy.enviarSemHtml();
      cy.get('[data-cy="erros"]').should('contain', 'E-mail inválido');
      cy.visit('/clientes'); cy.linhaCliente(c.id).find('summary').click(); cy.linhaCliente(c.id).find('[data-cy="email"]').should('have.text', c.email);
    });
  });

  it('RF0026/RNF0034/RN0021-RN0023: adiciona e altera endereço isoladamente e mantém finalidades obrigatórias', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit(`/clientes/${c.id}/enderecos`);
      for (const [campo, valor] of Object.entries(c).filter(([n]) => n.startsWith('endereco.'))) cy.get(`[name="${campo.replace('endereco.', '')}"]`).clear().type(valor);
      cy.get('[name="apelido"]').clear().type('Trabalho'); cy.get('[data-cy="salvar"]').click();
      cy.get('[data-cy="endereco"]').should('have.length', 2);
      cy.contains('[data-cy="endereco"]', 'Trabalho').find('[data-cy="editar-endereco"]').click();
      cy.get('[name="numero"]').clear().type('456'); cy.get('[data-cy="salvar"]').click();
      cy.contains('[data-cy="endereco"]', 'Trabalho').should('contain', '456');
      cy.visit(`/clientes/editar/${c.id}`); cy.get('[name="email"]').should('have.value', c.email);
    });
  });

  it('RN0021/RN0022: impede retirar a última finalidade de cobrança/entrega', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit(`/clientes/${c.id}/enderecos`); cy.get('[data-cy="editar-endereco"]').click();
      cy.get('[name="cobranca"]').uncheck(); cy.get('[name="entrega"]').uncheck(); cy.get('[data-cy="salvar"]').click();
      cy.get('[data-cy="erros"]').should('contain', 'RN0021').and('contain', 'RN0022');
    });
  });

  it('RF0027/RN0024/RN0025: cadastra múltiplos cartões e define exatamente um preferencial', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit(`/clientes/${c.id}/cartoes`);
      ['4111111111111111','5555555555554444'].forEach((numero, indice) => {
        cy.get('[name="numero"]').type(numero); cy.get('[name="nomeImpresso"]').type(c.nome);
        cy.get('[name="bandeira"]').select(indice === 0 ? 'Visa' : 'Mastercard'); cy.get('[name="codigoSeguranca"]').type('123'); cy.get('[data-cy="salvar"]').click();
      });
      cy.get('[data-cy="cartao"]').should('have.length', 2); cy.get('[data-cy="preferencial"]').should('have.length', 1);
      cy.contains('[data-cy="cartao"]', '4444').find('[data-cy="definir-preferencial"]').click();
      cy.contains('[data-cy="cartao"]', '4444').find('[data-cy="preferencial"]').should('be.visible');
      cy.get('[data-cy="preferencial"]').should('have.length', 1); cy.get('body').should('not.contain', '5555555555554444');
    });
  });

  it('RN0024/RN0025: rejeita cartão incompleto, CVV inválido e bandeira não cadastrada', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit(`/clientes/${c.id}/cartoes`); cy.enviarSemHtml(); cy.get('[data-cy="erros"]').should('contain','nome impresso');
      cy.get('[name="numero"]').type('4111111111111111'); cy.get('[name="nomeImpresso"]').type(c.nome); cy.get('[name="codigoSeguranca"]').type('1');
      cy.get('[name="bandeira"]').then(select => select.append('<option value="Inexistente">Inexistente</option>')); cy.get('[name="bandeira"]').select('Inexistente');
      cy.enviarSemHtml(); cy.get('[data-cy="erros"]').should('contain','RN0025').and('contain','3 ou 4'); cy.get('[data-cy="cartao"]').should('not.exist');
    });
  });

  it('RF0028/RNF0031-RNF0033: troca somente senha e rejeita senha atual incorreta', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit(`/clientes/${c.id}/senha`); cy.get('[name="senhaAtual"]').type('Incorreta@2026'); cy.get('[name="senha"]').type('NovaSenha@2026'); cy.get('[name="confirmacaoSenha"]').type('NovaSenha@2026'); cy.get('[data-cy="salvar"]').click();
      cy.get('[data-cy="erros"]').should('contain','Senha atual incorreta');
      cy.get('[name="senhaAtual"]').type(c.senha); cy.get('[name="senha"]').type('NovaSenha@2026'); cy.get('[name="confirmacaoSenha"]').type('NovaSenha@2026'); cy.get('[data-cy="salvar"]').click();
      cy.get('[data-cy="sucesso"]').should('contain','Senha alterada');
      cy.visit(`/clientes/${c.id}/senha`); cy.get('[name="senhaAtual"]').type('NovaSenha@2026'); cy.get('[name="senha"]').type('OutraSenha@2026'); cy.get('[name="confirmacaoSenha"]').type('OutraSenha@2026'); cy.get('[data-cy="salvar"]').click();
      cy.get('[data-cy="sucesso"]').should('contain','Senha alterada'); cy.linhaCliente(c.id).find('summary').click(); cy.linhaCliente(c.id).find('[data-cy="email"]').should('have.text',c.email);
    });
  });

  it('RF0025/RN0027: consulta transações e ranking de cliente sem compras', () => {
    cy.cadastrarCliente().then(c => { cy.visit(`/clientes/${c.id}/transacoes`); cy.get('[data-cy="sem-transacoes"]').should('be.visible'); cy.get('[data-cy="ranking"]').should('have.text','0'); });
  });

  it('RF0025/RN0027: lista compras aprovadas e reprovadas, mas ranking conta só efetivadas', () => {
    // Intervenção: dados de compras são fixtures do perfil e2e; não há endpoint de escrita de teste.
    cy.visit('/clientes'); cy.contains('[data-cy="cliente"]', 'Cliente histórico de teste').find('summary').click();
    cy.contains('[data-cy="cliente"]', 'Cliente histórico de teste').find('[data-cy="transacoes"]').click();
    cy.get('[data-cy="transacao"]').should('have.length',3); cy.get('[data-cy="ranking"]').should('have.text','2');
    cy.get('[data-cy="transacao"]').should('contain','REPROVADA').and('contain','ENTREGUE');
  });

  it('RNF0011: consulta filtrada responde em até 1 segundo no ambiente de teste aquecido', () => {
    cy.cadastrarCliente().then(c => {
      let duracao;
      cy.intercept('GET', '/clientes?*', req => {
        const inicio = Date.now(); req.on('after:response', () => { duracao = Date.now() - inicio; });
      }).as('consulta');
      cy.get('[data-cy="filtros"] summary').click(); cy.get('#f-cpf').type(c.cpf); cy.get('[data-cy="consultar"]').click();
      cy.wait('@consulta'); cy.then(() => expect(duracao, 'tempo da resposta HTTP (ms)').to.be.lessThan(1001));
      cy.get('[data-cy="cliente"]').should('have.length',1);
    });
  });

  it('RNF0012: registra alterações com antes/depois, data e responsável sem expor senha', () => {
    cy.cadastrarCliente().then(c => {
      cy.visit(`/clientes/editar/${c.id}`); cy.get('[name="nome"]').clear().type('Nome atualizado para auditoria'); cy.get('[data-cy="salvar"]').click();
      cy.visit(`/clientes/${c.id}/historico`);
      cy.contains('[data-cy="log"]','ALTERAR').should('contain',c.nome).and('contain','Nome atualizado para auditoria').and('contain','operador-local');
      cy.get('body').should('not.contain',c.senha).and('not.contain','pbkdf2$'); cy.screenshot('RNF0012-historico-cadastral');
    });
  });
});
