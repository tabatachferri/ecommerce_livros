# Livraria HF

O módulo de clientes foi corrigido para recuperar a entrega de 21/09/2026. O código alterado contém comentários de intervenção e referências aos requisitos. As outras páginas do e-commerce continuam em evolução.

## Executar o CRUD

Requisitos locais: Java 25 e Maven (ou o Maven Wrapper do projeto). Na raiz do projeto, pelo terminal PowerShell:

```powershell
.\scripts\iniciar-clientes.ps1
```

Abra `http://localhost:8080/admin`. Os links de cadastro, consulta, alteração e inativação levam ao módulo funcional. O H2 em arquivo grava os clientes em `data/ecommerce.mv.db` e mantém os dados após reiniciar. Não exclua essa pasta para reiniciar a aplicação.

No IntelliJ, também é possível executar `EcommerceLivrosApplication` usando o JDK 25. Não execute dois servidores na mesma porta ou sobre o mesmo banco de arquivo.

## Demonstrar pelos testes de interface

No primeiro terminal:

```powershell
.\scripts\iniciar-clientes.ps1 -Testes
```

O perfil `e2e` usa exclusivamente um banco em memória na porta 8081, sem tocar nos clientes locais. Ele inclui um cliente e três compras sintéticas para testar histórico e ranking. Reiniciar esse servidor recria somente o banco de testes.

No segundo terminal:

```powershell
npm ci
npm run test:e2e
```

O projeto já usa Cypress. O professor permite essa ferramenta, embora a apresentação inicial previsse Selenium. Para exibir o executor em sala, use `npm run test:e2e:abrir`, selecione E2E e abra `clientes.cy.js`. As ações de cadastro, consulta, alteração e inativação são executadas pelos testes, não manualmente.

Se o terminal definir `ELECTRON_RUN_AS_NODE`, remova apenas essa variável antes de iniciar o Cypress:

```powershell
Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
npm run test:e2e
```

O relatório fica em `output/testes/resultado.json`, o vídeo em `output/testes/videos` e as capturas em `output/testes/screenshots`. Os casos criam seus clientes pela interface, sem API para limpar ou manipular o banco. `npm run test:e2e` mantém a regressão das quatro suítes anteriores; os testes temporais de reservas usam o perfil e o comando próprios descritos abaixo.

Testes Java complementares:

```powershell
.\scripts\maven-cliente.ps1 test
```

## Rastreabilidade da entrega

| Requisito | Implementação e comprovação |
| --- | --- |
| RF0021 | Cadastro completo pela UI, ID gerado pelo banco e confirmação de sucesso. |
| RF0022 | Edição carrega o cadastro existente e altera só dados pessoais. Testes conferem preservação de e-mail, código, senha e status inativo. |
| RF0023 | Inativação por POST. Cliente permanece consultável e pode ser reativado. Não existe exclusão física. |
| RF0024 | Filtros isolados/combinados por dados pessoais, todos os componentes do endereço, código e status. Consulta usa condições no banco. |
| RF0025 | Tela de transações reais, incluindo compras reprovadas. Testes de interface usam fixtures isoladas para conferir três transações. |
| RF0026 | Múltiplos endereços com apelido e manutenção independente. |
| RF0027 | Múltiplos cartões com exatamente um preferencial. Escritas no mesmo cliente são serializadas para manter essa regra. |
| RF0028 | Troca isolada da senha com senha atual e confirmação. |
| RN0021/RN0022 | Pelo menos um endereço de cobrança e um de entrega. A edição não pode retirar a última finalidade obrigatória. |
| RN0023 | Tipo de residência/logradouro, logradouro, número, bairro, CEP, cidade, estado e país obrigatórios. Observações opcionais. |
| RN0024/RN0025 | Número, nome, bandeira e CVV validados. Bandeiras vêm da tabela carregada por `data.sql`. Número protegido, CVV não persistido. |
| RN0026 | Gênero, nome, nascimento, CPF, telefone com tipo/DDD/número, e-mail, senha e endereço residencial. Validações no servidor e na interface. |
| RN0027 | Ranking numérico = quantidade de compras APROVADA, EM TRANSPORTE ou ENTREGUE. Compras reprovadas não contam. Critério técnico escolhido porque o DRS não especifica uma fórmula. |
| RNF0031/RNF0032 | Mínimo de 8 caracteres, maiúscula, minúscula, especial e confirmação igual. Limite técnico de 128 caracteres. |
| RNF0033 | Hash PBKDF2 com salt aleatório. Testes Java inspecionam persistência e validam a senha sem armazenar texto puro. |
| RNF0034 | Endereços adicionados/editados separadamente dos dados pessoais. |
| RNF0035 | Chave de cliente gerada pelo banco e preservada em todas as operações. |
| RNF0011 | Teste de interface mede resposta HTTP de uma consulta filtrada no servidor aquecido. Não substitui teste de carga em outro ambiente. |
| RNF0012 | Cada escrita cadastral registra data/hora, responsável e antes/depois na mesma transação. Senha, número completo do cartão e CVV ficam fora do log. |
| RNF0013 | Script idempotente inicializa as bandeiras de cartão necessárias a este módulo. Domínios dos módulos futuros ainda serão acrescentados. |

Cada teste da suíte indica seus RFs/RNs/RNFs no título. CPF com dígitos verificadores, formatos e unicidade de CPF/e-mail são verificações de consistência adotadas na implementação; o DRS não possui IDs separados para elas.

## Decisões e limites

A referência recebida foi `DRS_LES_2_2026.docx` (versão 0.7). O enunciado da entrega cita `DRS_LES_1_2026`; é necessário comparar esse arquivo se o professor fornecer uma versão diferente.

O endereço inicial atende às finalidades residencial, cobrança e entrega. Depois, o cliente pode cadastrar outros endereços e separar essas finalidades, mantendo ao menos um de cada tipo obrigatório.

A autenticação administrativa foi acrescentada aos comandos de despacho e confirmação de entrega. As rotas anteriores continuam usando o contexto local da demonstração; o histórico dessas operações identifica a conta do sistema operacional como `operador-local/nome-da-conta`. A proteção completa dos demais módulos permanece pendente.

A consulta de transações usa dados persistidos. A finalização registra a compra em `TransacaoCliente` com status EM PROCESSAMENTO. O incremento de pagamento atualiza esse mesmo registro para APROVADA ou REPROVADA e baixa estoque somente após aprovação. A reserva temporária agora bloqueia unidades sem baixar o físico, libera-as na reprovação ou expiração e preserva o prazo original dos pedidos pendentes. As interpretações necessárias desse incremento estão registradas no [roteiro de reservas](docs/ENTREGA_RESERVAS_CARRINHO.md).

H2 é o banco temporário permitido pelo DVP. A migração para PostgreSQL permanece uma etapa futura. A chave AES configurada é exclusiva da demonstração; o ambiente definitivo deverá fornecer `LIVRARIA_CHAVE_CARTOES` com 32 bytes aleatórios em Base64.

As telas ativas do CRUD estão em `cliente-form.html`, `clientes.html` e `cliente-*`. As rotas antigas de cadastro/consulta administrativa redirecionam para essas telas; elas não usam as tabelas fictícias do protótipo.

## Entrega seguinte: criação de pedido

O fluxo de catálogo, carrinho e checkout está implementado conforme RF0031–RF0038, até o status EM PROCESSAMENTO. A preparação inclui cadastro de livros e entrada em estoque, além do módulo de clientes existente. Consulte [o roteiro da entrega de pedidos](docs/ENTREGA_PEDIDOS.md) para regras de pagamento, fórmula de frete, cenários e comandos.

Com o servidor `-Testes` atualizado em execução, use `npm run test:e2e:pedidos` ou abra `pedidos.cy.js` na janela do Cypress. A suíte de criação termina em EM PROCESSAMENTO; a validação posterior tem suíte própria.

Registro histórico de 14/10/2026: 60 testes Cypress aprovados (45 de clientes e 15 de pedidos), sem falhas ou casos ignorados. Os 13 testes Java também passaram. A execução de interface levou aproximadamente 5 minutos e 41 segundos no ambiente local. O arquivo `output/testes/resultado.json` é substituído a cada execução e apresenta a rodada mais recente.

Referências técnicas utilizadas: [validação de formulários no Spring](https://spring.io/guides/gs/validating-form-input/), [configuração do Cypress](https://docs.cypress.io/app/references/configuration) e [capturas e vídeos no Cypress](https://docs.cypress.io/app/guides/screenshots-and-videos).

## Validação do pagamento e baixa de estoque

<!-- Intervenção: documenta as ações do novo incremento e o comando adicionado ao package.json. -->
Na administração, `/admin/pedidos` apresenta os pedidos reais e a ação **Validar pagamento**. O serviço verifica cupons e o aceite de cada cartão, registra APROVADA ou REPROVADA e atualiza o histórico do cliente. A aprovação baixa todos os itens em uma transação; reenvios não repetem a baixa. A diferença em cupom de troca fica indisponível até a aprovação da compra de origem.

No perfil `e2e`, a operadora é explicitamente simulada com cartões sintéticos. No perfil normal, cartões aguardam uma integração real; a falta de retorno mantém EM PROCESSAMENTO. Consulte [os cenários e o roteiro de pagamento](docs/ENTREGA_PAGAMENTO.md).

Após `./scripts/iniciar-clientes.ps1 -Testes`, execute `npm run test:e2e:pagamento`, ou abra **pagamento.cy.js** em `npm run test:e2e:abrir`. `npm run test:e2e` executa a regressão de clientes, criação de pedidos, pagamento e entrega, sem exigir o relógio especial de reservas. Os testes Java usam `./scripts/maven-cliente.ps1 test`; o agente Mockito é iniciado com a JVM para evitar falha de autoanexo no Java 25/Windows.

Verificação do incremento de pagamento em 18/10/2026: **39 testes Java e 67 testes Cypress aprovados**, sem falhas ou testes ignorados. A regressão inclui os 45 cenários de clientes, 15 de criação de pedidos e 7 de pagamento. Foram utilizados banco em memória e servidor isolados na porta 8181; os comandos de apresentação acima utilizam 8081. Consulte [o resumo da validação](output/testes/pagamento-18-10/resumo-validacao.json) e [o relatório Cypress completo](output/testes/pagamento-18-10/resultado-cypress-final.json).

## Despacho e confirmação de entrega

<!-- Intervenção RF0039/RF0040: documenta as ações administrativas, a preparação do acesso e a suíte de interface. -->
Em `/admin/pedidos`, o administrador pode despachar pedidos **APROVADA**, que passam para **EM TRANSPORTE**, e confirmar sua entrega, passando para **ENTREGUE**. As datas e o histórico são persistidos junto com a auditoria do administrador responsável. Reenvios não repetem a operação nem a baixa de estoque.

No banco isolado iniciado com `./scripts/iniciar-clientes.ps1 -Testes`, entre em `/admin/acesso` com **admin.hf** e **Entrega@2026**. Essas credenciais são exclusivas do perfil `e2e`. Execute `npm run test:e2e:entregas`, ou selecione **entregas.cy.js** no Cypress aberto por `npm run test:e2e:abrir`. O comando geral `npm run test:e2e` inclui as quatro suítes.

Para configurar seu próprio administrador no perfil comum, execute `./scripts/configurar-admin.ps1` e, no mesmo terminal, `./scripts/iniciar-clientes.ps1`. O script pede usuário e senha, configura o hash temporariamente no ambiente e não altera a base. Sem configuração, o perfil comum não tem uma senha administrativa padrão.

Consulte [o roteiro de despacho e entrega](docs/ENTREGA_DESPACHO_ENTREGA.md) para os requisitos, os testes e os limites deste incremento. O acesso recém-implementado protege estes dois comandos e a saída administrativa; as rotas dos módulos anteriores ainda precisam da integração completa de autenticação.

Verificação deste incremento em 18/10/2026: **67 testes Java e 74 testes Cypress aprovados**, sem falhas ou casos ignorados. O Cypress foi executado em duas rodadas com o mesmo executável e a mesma base isolada: 7 cenários novos de entrega e 67 de regressão (45 clientes, 7 pagamento, 15 pedidos). Consulte [o resumo de validação](output/testes/entregas-18-10/resumo-validacao.json), [o relatório consolidado](output/testes/entregas-18-10/resultado-cypress-final.json) e [o vídeo dos novos cenários](output/testes/entregas-18-10/entregas.cy.js.mp4).

## Reservas e expiração do carrinho

<!-- Intervenção RN0032/RN0044/RN0045/RNF0042: separa a nova cobertura temporal dos resultados históricos anteriores. -->
O carrinho reserva as unidades solicitadas sem descontar o estoque físico. O catálogo apresenta físico, reservado e disponível. O prazo inicial de **30 minutos**, configurável por `LIVRARIA_CARRINHO_PRAZO=PT30M`, conta da última inclusão bem-sucedida, inclusive ao acrescentar o mesmo livro. Editar quantidade, navegar, escolher endereço ou cartão não renova. O aviso começa cinco minutos antes do vencimento; o prazo configurado não pode ser inferior a esses cinco minutos.

O servidor revisa as reservas por agendamento, mesmo sem a visita do dono. A interface consulta o acompanhamento a cada dois segundos, usando o relógio do servidor. Ao expirar, os produtos permanecem na listagem como retirados, sem unidades nos totais; uma nova inclusão reativa somente a quantidade solicitada. Aprovação converte a reserva em uma baixa; reprovação e expiração liberam o bloqueio sem baixar o físico.

Pedido EM PROCESSAMENTO conserva o prazo da última inclusão. Se expirar, seus itens e valores registrados permanecem, a marca técnica `reservaExpirada` impede aprovação tardia e nenhum novo status é criado. Somente cupons de troca do próprio pedido podem ser devolvidos; a diferença continua indisponível, e crédito legado já convertido exige conferência.

Para executar os limites temporais de forma reproduzível, use um primeiro terminal:

```powershell
$env:LIVRARIA_CARRINHO_PRAZO = 'PT30M'
.\scripts\iniciar-clientes.ps1 -Testes -Reservas
```

O perfil adicional `reservas-e2e`, combinado com `e2e`, usa banco em memória e um relógio congelado que os testes podem avançar. A API `/__testes/relogio` existe somente nessa combinação; ela apenas simula o tempo e não altera o banco para fabricar resultados. O perfil comum e `-Testes` sem `-Reservas` não expõem essa API.

Aguarde a inicialização do servidor e mantenha o terminal aberto. No perfil especial, o tempo só muda quando os testes avançam o relógio; para observar a contagem natural pela interface, use `-Testes` sem `-Reservas` com as suítes anteriores.

Em outro terminal, execute:

```powershell
npm run test:e2e:reservas
```

Para executar também os limites temporais, mantenha o servidor `-Testes -Reservas` e use `npm run test:e2e:completo`, que inclui as seis suítes atuais, com trocas. O comando anterior `npm run test:e2e` continua executando os 74 cenários de regressão com o servidor `-Testes` comum. No executor aberto por `npm run test:e2e:abrir`, selecione `reservas.cy.js` somente quando o perfil temporal estiver ativo.

Verificação em **19/10/2026: 92 testes Java e 84 cenários Cypress aprovados**, sem falhas ou casos ignorados. São 24 testes Java específicos de reservas, incluindo a entrada concorrente em estoque durante a aprovação de pedido legado. O Cypress foi executado em duas rodadas com o mesmo executável e a mesma base isolada: dez cenários de reservas e 74 de regressão (45 clientes, sete entregas, sete pagamento, quinze pedidos). Os registros de 18/10/2026 permanecem históricos dos incrementos anteriores. Consulte o [resumo da validação](output/testes/reservas-19-10/resumo-validacao.json), o [relatório consolidado](output/testes/reservas-19-10/resultado-cypress-final.json) e o [vídeo das reservas](output/testes/reservas-19-10/reservas.cy.js.mp4); os relatórios originais, os vídeos da regressão e as capturas também estão arquivados nessa pasta.

Consulte [o roteiro de reservas e expiração](docs/ENTREGA_RESERVAS_CARRINHO.md) para comandos, rastreabilidade, tratamento de dados antigos e riscos. O valor do prazo, o bloqueio por unidades, a renovação somente por inclusão e o destino de pedidos/cupons vencidos são interpretações que devem ser comunicadas ao professor; não foram atribuídas ao DRS como novos requisitos.

## Trocas, recebimento e cupons

<!-- Intervenção RF0041–RF0045/RF0054: documenta a nova suíte sem alterar os registros das entregas anteriores. -->
Em `/minhas-compras`, o cliente consulta suas compras entregues e solicita a troca dos livros e quantidades desejados. A administração utiliza `/admin/trocas` para autorizar, notificar e confirmar o recebimento, escolhendo explicitamente se as unidades retornam ao estoque. Cada recebimento gera um cupom próprio do cliente, no valor das unidades pelo preço histórico do item, sem frete.

Uma solicitação parcial mantém a compra ENTREGUE. Quando todas as unidades vendidas estão incluídas em solicitações, a compra acompanha o conjunto de registros: EM TROCA, TROCA AUTORIZADA e TROCADO. Os itens e os valores da compra original são preservados. Reenvios não duplicam solicitação, notificação, crédito ou reentrada.

O recebimento aceita EM TROCA ou TROCA AUTORIZADA, conforme a interpretação registrada do DRS. A notificação é interna à aplicação. A origem da reentrada usa a última entrada do livro com data igual ou anterior à compra, sem rastreamento de lote por exemplar. O cliente continua identificado pelo contexto local da sessão escolhido no catálogo; esse mecanismo não representa autenticação completa por login.

Para executar somente os doze cenários novos, inicie `./scripts/iniciar-clientes.ps1 -Testes` e, em outro terminal, execute:

```powershell
npm run test:e2e:trocas
```

Ou abra `trocas.cy.js` no executor de `npm run test:e2e:abrir`. A suíte cria as pré-condições pela interface e autentica o administrador com a credencial acadêmica do perfil `e2e`. `npm run test:e2e` mantém os 74 cenários anteriores. Para as seis suítes, incluindo reservas e trocas, use o servidor `-Testes -Reservas` e `npm run test:e2e:completo`, com 96 cenários.

Verificação em **19/10/2026: 119 testes Java e 96 cenários Cypress aprovados**, sem falhas, erros ou casos ignorados. São 24 testes Java de serviço de troca e três novos testes web. O Cypress foi executado em duas rodadas do mesmo executável e da mesma base isolada: doze cenários novos de troca e 84 de regressão (45 clientes, sete entregas, sete pagamentos, quinze pedidos e dez reservas). Consulte o [resumo da validação](output/testes/trocas-19-10/resumo-validacao.json), o [relatório consolidado](output/testes/trocas-19-10/resultado-cypress-final.json) e o [vídeo dos cenários de troca](output/testes/trocas-19-10/trocas.cy.js.mp4). Relatórios originais, XMLs Java, vídeos e capturas também estão arquivados nessa pasta; as evidências dos incrementos anteriores permanecem históricas.

Consulte [o roteiro de trocas e cupons](docs/ENTREGA_TROCAS.md) para rastreabilidade, cenários, instruções e interpretações que devem ser esclarecidas com o professor.


<!-- Intervenção RF0055/RNF0043/RNF0011: implementação e executor exclusivos desta entrega. -->
## Entrega de análise gráfica por categoria

O gráfico agora usa pedidos reais ENTREGUE, comparação mensal por categoria e acesso administrativo.
Para apresentar somente esta entrega com PostgreSQL isolado e navegador visível, execute `./scripts/testar-grafico.ps1 -Visivel`.
Para usar o PostgreSQL persistente, execute `./scripts/iniciar-grafico.ps1` e autentique-se em `/admin/acesso`.
Consulte [critérios, rastreabilidade e roteiro do gráfico](docs/ENTREGA_GRAFICO_VENDAS.md).
