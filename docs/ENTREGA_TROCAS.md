# Trocas, recebimento e cupons

<!-- Intervenção: registra o fluxo implementado, as interpretações do DRS e os resultados comprovados nos relatórios arquivados. -->
O cliente consulta suas compras entregues, seleciona livros e quantidades e registra a solicitação. O administrador consulta as trocas, autoriza o envio e confirma o recebimento, indicando se as unidades devem retornar ao estoque. Cada recebimento gera um cupom de troca exclusivo do cliente, calculado a partir do item vendido.

## Rastreabilidade

| Requisito do DRS | Comportamento implementado |
| --- | --- |
| RF0041 / RN0041 / RN0043 | Solicitar troca de unidades dos itens de uma compra ENTREGUE pertencente ao cliente selecionado. As quantidades solicitadas não podem superar o saldo ainda elegível. |
| RF0042 / RN0046 | Autorizar uma solicitação EM TROCA, registrando TROCA AUTORIZADA e uma notificação persistida para o cliente. |
| RF0043 | Consultar na administração os registros reais, seus itens, quantidades, estados e vínculos de recebimento. |
| RF0044 / RN0042 | Confirmar recebimento, registrar TROCADO e a decisão explícita de retorno ao estoque. A interpretação dos estados aceitos está descrita abaixo. |
| RF0045 | Gerar um cupom por solicitação recebida, pertencente ao cliente da compra e disponível para outra compra. |
| RF0054 | Quando o administrador escolher retorno ao estoque, registrar uma entrada e acrescentar exatamente as unidades recebidas. |
| RNF0012 | Registrar data, hora, responsável e dados anteriores/posteriores das escritas, incluindo notificação, crédito e reentrada. |

O DRS permanece a referência normativa. Não foram criados motivo obrigatório, prazo de solicitação, fluxo de rejeição administrativa ou campo de rastreamento. A chave do formulário e o token administrativo são controles técnicos de reenvio e autorização, sem acrescentar dados de negócio exigidos do cliente.

## Compras e solicitações

Em `/minhas-compras`, o cliente vê suas compras, solicitações, notificações e cupons. O link de nova solicitação é apresentado para compras **ENTREGUE**. O formulário `/troca?pedidoId=...` lista os itens e o saldo de unidades que ainda podem ser solicitadas; zero significa que o item não foi selecionado.

Cada envio cria **um registro de troca por item selecionado**. Selecionar dois livros no mesmo formulário cria dois registros. Uma nova solicitação parcial do mesmo livro cria outro registro e respeita o total das quantidades já comprometidas, mesmo que as solicitações anteriores já tenham sido autorizadas ou recebidas.

O estado da compra acompanha a soma de suas solicitações:

| Situação | Estado da compra |
| --- | --- |
| Há unidades vendidas ainda não incluídas em solicitações | ENTREGUE |
| Todas as unidades foram solicitadas e ainda existe troca EM TROCA | EM TROCA |
| Todas foram solicitadas, todas autorizadas ou recebidas e ainda existe recebimento pendente | TROCA AUTORIZADA |
| Todas foram solicitadas e recebidas | TROCADO |

Os registros individuais mantêm seus próprios estados. Assim, uma solicitação parcial pode estar TROCADO enquanto a compra continua ENTREGUE. A compra preserva os itens, preços, frete e total originais; o histórico do cliente atualiza a mesma transação quando o estado integral muda, sem registrar uma nova venda.

O reenvio do mesmo formulário, com a mesma chave e as mesmas quantidades, retorna suas solicitações anteriores. Ele não duplica unidades, cupons ou entradas. Alterar os itens de uma chave já usada é recusado.

## Autorização e recebimento

O administrador entra em `/admin/acesso` e utiliza `/admin/trocas`. A autorização muda EM TROCA para **TROCA AUTORIZADA** e gera uma única mensagem consultável pelo cliente, orientando o envio do produto. A notificação é interna à aplicação; não foi acrescentada uma obrigação de envio por e-mail, SMS ou outro canal não definido no DRS.

O recebimento aceita **EM TROCA ou TROCA AUTORIZADA**. Essa leitura mantém o recebimento literal citado em RF0044 e também permite a sequência com autorização de RF0042. A divergência precisa ser apresentada ao professor como ponto de esclarecimento.

Antes de receber, o administrador escolhe **Sim** ou **Não** para retorno ao estoque. Não escolher uma opção não equivale a autorizar uma reentrada. O primeiro recebimento grava a decisão; reenviá-lo com a mesma decisão preserva o resultado, e tentar alterar uma decisão já concluída é recusado.

A transação reúne o recebimento, o cupom, a entrada opcional, a atualização da compra e a auditoria. Uma falha impede apresentar uma conclusão parcial. A autorização repetida não duplica a notificação, e uma autorização atrasada não desfaz um recebimento já concluído.

## Valor e utilização do cupom

O crédito corresponde à **quantidade recebida multiplicada pelo preço unitário registrado no item da venda**. O preço atual do catálogo não redefine o crédito. O frete da compra não integra esse cálculo.

Na massa de demonstração, o pedido possui dois exemplares do livro A a R$ 12,00 e um exemplar de B a R$ 18,00, com frete de R$ 12,00 e total de R$ 54,00. Receber uma unidade de A gera R$ 12,00. Receber todos os itens gera dois cupons, de R$ 24,00 e R$ 18,00, totalizando R$ 42,00 em mercadorias.

O cupom somente é emitido **ao confirmar o recebimento**, com ou sem reentrada em estoque. É disponibilizado para o cliente da compra, tem código próprio e utiliza as validações do checkout existente: outro cliente não pode utilizá-lo e o mesmo crédito não pode pagar duas compras. A autorização isolada não gera crédito.

## Origem e custo da reentrada

Quando o retorno ao estoque é escolhido, o serviço busca a última entrada do livro com data igual ou anterior à data da compra e reaproveita seu custo e fornecedor. A entrada de devolução recebe a data atual e a quantidade da troca. Não são solicitados custo ou fornecedor ao cliente nem ao administrador durante o recebimento.

Esse critério é uma decisão técnica: a venda atual não possui rastreamento do lote ou de cada exemplar. A correspondência por livro e data não comprova qual lote físico foi vendido. Se não existir uma entrada elegível com custo e fornecedor, a operação com reentrada exige conferência e não conclui parcialmente a emissão do cupom.

## Identidade e proteção das rotas

As novas rotas administrativas exigem a sessão do administrador; os comandos POST exigem também o token `_csrf`. A consulta GET `/admin/trocas` exige autenticação, sem exigir o envio desse token na URL. O responsável das operações é obtido da sessão, sem aceitar um nome enviado no formulário.

O contexto do cliente continua sendo o da demonstração local: escolher o cliente no catálogo identifica o carrinho da sessão. Isso **não representa autenticação de cliente por login**. A consulta e a solicitação reconferem a associação entre o pedido e esse cliente, inclusive ao reenviar uma chave já utilizada. Essa limitação precisa permanecer explícita na apresentação.

## Executar a demonstração automatizada

Os cenários preparam pela interface cliente, dois livros e entradas com estoque vinte. Realizam a compra com quantidades dois e um, validam o cartão sintético, despacham e confirmam a entrega. A preparação não utiliza API para inserir pedidos ou ajustar o banco.

Primeiro terminal, na raiz do projeto:

```powershell
.\scripts\iniciar-clientes.ps1 -Testes
```

Aguarde a inicialização na porta 8081 e mantenha o terminal aberto. O banco H2 é em memória. A operadora utiliza cartões sintéticos de demonstração, sem cobrança real. Para as ações administrativas, a suíte entra pela interface com `admin.hf` e `Entrega@2026`, credenciais exclusivas do perfil `e2e`.

Segundo terminal:

```powershell
npm ci
npm run test:e2e:trocas
```

Para apresentar o executor, use `npm run test:e2e:abrir`, selecione E2E e abra `trocas.cy.js`. Se `ELECTRON_RUN_AS_NODE` estiver definido no terminal, remova somente essa variável antes de abrir o Cypress, conforme o README.

Os doze cenários cobrem:

1. Troca parcial com autorização, notificação, reentrada, cupom de R$ 12,00 e auditoria.
2. Troca total com dois registros, estados da compra e cupons separados sem frete.
3. Recebimento diretamente EM TROCA, sem reentrada, com o crédito devido.
4. Solicitações parciais acumuladas, saldo esgotado e decisões independentes de retorno ao estoque.
5. Seleção vazia e quantidade superior à vendida, incluindo a guarda no servidor.
6. Reenvio da chave original sem duplicação da solicitação.
7. Bloqueio de solicitação antes da entrega: EM PROCESSAMENTO, APROVADA e EM TRANSPORTE.
8. Bloqueio de solicitação de compra REPROVADA.
9. Ausência de administrador e token ausente ou inválido nas novas rotas.
10. Escolha obrigatória de estoque e reenvios sem duplicar crédito, reentrada ou notificação.
11. Uso do cupom recebido em outra compra e recusa de utilização repetida.
12. Impedimento de outro cliente solicitar a troca ou usar o crédito do dono.

O caminho principal usa formulários reais. As requisições diretas ficam restritas às guardas ou aos reenvios que a interface não oferece. Campos desabilitados ou limites HTML são alterados pelo teste apenas para comprovar que a proteção também existe no servidor.

`npm run test:e2e` preserva as quatro suítes anteriores, com 74 cenários, e não inclui trocas. Para todas as seis suítes, incluindo reservas e trocas, iniciar o servidor com `-Testes -Reservas` e usar `npm run test:e2e:completo`; são 96 cenários. A suíte específica de trocas não depende do relógio especial, mas também pode rodar nesse servidor junto da regressão temporal.

Testes Java:

```powershell
.\scripts\maven-cliente.ps1 test
```

## Verificação e evidências

Em **19/10/2026**, os relatórios Surefire registram **119 testes Java aprovados**, sem falhas, erros ou casos ignorados. Incluem os 24 casos de `TrocaServiceTests` e três novos testes de acesso/integração web, além da regressão anterior.

Os **96 cenários Cypress passaram**, sem falhas, pendências ou casos ignorados. Foram duas rodadas do mesmo executável e da mesma base isolada: doze cenários novos de trocas e 84 de regressão (45 clientes, sete entregas, sete pagamentos, quinze pedidos e dez reservas). Os cenários de troca criam e concluem as compras pela interface, autorizam e recebem os livros, conferem crédito, reentrada, notificação, auditoria e uso do cupom em outra compra.

As evidências estão preservadas em `output/testes/trocas-19-10/`: [resumo da validação](../output/testes/trocas-19-10/resumo-validacao.json), [relatório Cypress consolidado](../output/testes/trocas-19-10/resultado-cypress-final.json) e [vídeo dos doze cenários novos](../output/testes/trocas-19-10/trocas.cy.js.mp4). A pasta contém também os dois relatórios originais, os XMLs Java, os cinco vídeos da regressão, as capturas e o manifesto de hashes. O consolidado identifica suas duas rodadas e o mesmo executável; não representa uma única execução de 96 casos. Os resultados históricos anteriores permanecem nas respectivas pastas.

## Interpretações para esclarecer com o professor

| Ponto | Decisão registrada |
| --- | --- |
| Estado aceito no recebimento | RF0044 cita EM TROCA e o fluxo de autorização produz TROCA AUTORIZADA. O recebimento aceita ambos, sem tornar a autorização uma pré-condição adicional não expressa no requisito literal. |
| Valor do crédito | Usa quantidade recebida e preço unitário histórico do item, sem frete. Confirmar a leitura do valor dos produtos em relação ao documento. |
| Quantidade de registros e cupons | Cada item selecionado gera um registro por solicitação, e cada registro recebido gera um cupom. Solicitações parciais posteriores respeitam o saldo acumulado das unidades vendidas. |
| Origem da reentrada | Última entrada do mesmo livro com data igual ou anterior à compra. Não há vínculo de lote por exemplar; o critério não deve ser apresentado como rastreamento físico completo. |
| Canal da notificação | Mensagem persistida e consultável na aplicação. Não foi presumido um canal externo obrigatório. |
| Identificação do cliente | Usa o contexto local da sessão, reconfirmando a propriedade do pedido. A autenticação completa do cliente não foi implementada por este incremento. |

Esses pontos devem ser comunicados como interpretações da implementação. Este roteiro não registra confirmação do professor nem transforma as decisões técnicas em novos requisitos do DRS.
