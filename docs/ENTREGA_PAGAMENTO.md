# Validação do pagamento e baixa de estoque

Este incremento dá continuidade ao pedido já registrado em **EM PROCESSAMENTO**. A operação administrativa **Validar pagamento**, em `/admin/pedidos`, solicita ao serviço de pagamento a consulta do resultado e apresenta o estado persistido. A interface não permite escolher o resultado da operadora, o status do pedido ou as quantidades a baixar.

## Requisitos do DRS

| Referência | Comportamento a demonstrar |
| --- | --- |
| RN0037 | Consultar a validade da forma de pagamento e aguardar o resultado correspondente. |
| RN0038 | Registrar APROVADA quando a forma de pagamento for válida, ou REPROVADA quando houver retorno de invalidez. |
| RN0028 / RF0053 | Registrar a baixa em estoque associada à venda aprovada, sem repetir a baixa em novas consultas do mesmo pedido. |
| RNF0012 | Registrar as operações de escrita com data, hora, responsável e dados da alteração. |

O cliente consulta o mesmo status e a mensagem de validação em `/pedido/{id}`. A tela administrativa identifica se a operadora de demonstração está ativa; a aplicação acadêmica continua utilizando o responsável local das operações existentes e não apresenta isso como autenticação. O cupom gerado pela diferença entre o valor dos cupons e o total da compra aguarda a aprovação antes de ficar disponível.

## Mínimo por cartão após os cupons

RN0034/RN0035: cada cartão deve receber pelo menos R$ 10,00 quando o saldo total para cartões for de R$ 10,00 ou mais. A exceção depende do saldo total positivo após os cupons ser inferior a R$ 10,00, não apenas da existência de um cupom. Saldo zero exige pagamento sem cartões. A soma dos cartões continua tendo de corresponder exatamente ao saldo. A validação ocorre em CompraService.finalizar, no servidor, com mensagem de erro no checkout.

## Operadora de demonstração

A operadora sintética é exclusiva dos perfis `e2e` e `demonstracao`. Ela não executa cobranças reais. Os retornos controlados permitem demonstrar as regras sem depender de um serviço externo contratado.

| Número sintético | Resultado da consulta |
| --- | --- |
| `4111111111111111` | Aceito |
| `5555555555554444` | Aceito |
| `4012888888881881` | Aceito — terceiro cartão distinto para a entrega final |
| `4000000000000002` | Recusado |
| `4000000000009995` | Operadora indisponível; sem decisão definitiva |
| Outro número | Sem retorno conhecido; sem decisão definitiva |

No perfil normal, pagamentos que incluem cartão permanecem **EM PROCESSAMENTO** enquanto não houver integração de operadora configurada. Compras cobertas somente por cupons são validadas contra a base do sistema, sem consulta à operadora. Não se considera a ausência de integração uma aprovação nem uma recusa. Os números sintéticos são dados de teste; a decisão é obtida no servidor, sem campo de resultado enviado pela tela.

O DRS não informa vencimento nem algoritmo de veracidade dos cupons. Nesta implementação, a validação posterior confere existência, tipo, titular, disponibilidade, valor registrado na compra e vínculo do uso do cupom de troca ao pedido. Não foram criados novos campos obrigatórios no checkout.

A parte da RN0028 referente à baixa após aprovação está implementada neste incremento. A reserva temporária de produtos e sua liberação por prazo serão tratadas junto de RN0044/RN0045; este incremento não declara concluída a parte de desbloqueio de produtos. A reprovação conserva as quantidades e devolve somente o crédito de troca vinculado ao próprio pedido, mantendo indisponível a diferença de uma compra reprovada.

<!-- Intervenção: preserva os pedidos existentes sem atribuir créditos antigos a uma compra por suposição. -->
Pedidos anteriores ao vínculo explícito do cupom podem recuperar esse vínculo quando existe exatamente um uso não reprovado, correspondente ao próprio pedido. Se há usos ambíguos ou uma diferença já utilizada antes da aprovação da origem, a validação é interrompida para conferência, sem reprovar automaticamente nem devolver crédito duplicado.

## Roteiro de demonstração

1. Cadastrar o cliente, o endereço, o cartão sintético, os livros e a entrada em estoque pelas funcionalidades existentes.
2. Criar um pedido pelo catálogo, carrinho e checkout e conferir **EM PROCESSAMENTO**.
3. Abrir `/admin/pedidos`, localizar o pedido e clicar em **Validar pagamento**.
4. Conferir o resultado persistido, consultar o estoque em `/admin/estoque` e o histórico em `/admin/operacoes`.
5. Clicar em **Consultar resultado** no pedido aprovado para verificar que a mesma venda não gera outra baixa.
6. Repetir com recusa e indisponibilidade, conferindo que não ocorre baixa indevida.

## Execução dos testes automatizados

Os comandos abaixo permitem repetir os testes. A rodada concluída está registrada na seção de resultados e nos arquivos de evidência indicados ao final.

```powershell
./scripts/maven-cliente.ps1 test
```

Para a interface, iniciar a aplicação com o perfil `e2e`, mantendo o banco de testes isolado:

```powershell
./scripts/iniciar-clientes.ps1 -Testes
```

Em outro terminal, a partir da raiz do projeto:

```powershell
npm run test:e2e:abrir
```

Selecionar **E2E Testing**, o navegador e a especificação de pagamento criada para este incremento. Para executar todas as especificações sem a interface de acompanhamento:

```powershell
npm run test:e2e
```

Os testes devem relacionar os resultados de aprovação, recusa, indisponibilidade e repetição da validação aos requisitos acima, verificando também os registros de escrita e as quantidades persistidas.

<!-- Intervenção: comando dedicado à nova suíte, para repetir somente esta etapa da apresentação. -->
Para executar somente a validação de pagamento e baixa:

```powershell
npm run test:e2e:pagamento
```

## Resultados verificados em 18/10/2026

<!-- Intervenção: resultados extraídos somente de execuções concluídas sobre o executável final. -->
`./scripts/maven-cliente.ps1 package` concluiu com **39 testes Java aprovados**, sem falhas, erros ou testes ignorados: 24 de pagamento/estoque, 2 de proteção dos retornos da operadora e 13 dos módulos anteriores. O executável foi gerado com sucesso.

`npm run test:e2e -- --config baseUrl=http://localhost:8181` concluiu com **67 testes Cypress aprovados**, sem falhas, pendências ou casos ignorados: 45 de clientes, 7 de pagamento e 15 de criação de pedidos. A duração informada pelo Cypress foi de aproximadamente 7 minutos e 14 segundos.

A verificação utilizou Electron 146, perfil `e2e` e H2 em memória exclusivo, na porta 8181. Os comandos usuais de apresentação continuam utilizando a porta 8081. O servidor isolado foi encerrado após a execução.

Evidências:

- [Resumo da validação e identificação do executável](../output/testes/pagamento-18-10/resumo-validacao.json).
- [Relatório completo da regressão Cypress](../output/testes/pagamento-18-10/resultado-cypress-final.json).
- Relatórios Java: `output/testes/pagamento-18-10/java`.
- Vídeo da nova suíte: `output/testes/videos/pagamento.cy.js.mp4`.
- Captura de aprovação e auditoria: `output/testes/screenshots/pagamento.cy.js/RF0053-pagamento-aprovado-estoque-auditoria.png`.

Essas evidências comprovam o comportamento no ambiente acadêmico descrito. A operadora permanece simulada nos testes, sem transação financeira real.
