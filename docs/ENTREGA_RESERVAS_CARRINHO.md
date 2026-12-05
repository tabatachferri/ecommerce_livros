# Reservas e expiração do carrinho

<!-- Intervenção: documenta o incremento de reservas, seus testes e as interpretações que precisam ser comunicadas ao professor. -->
O carrinho bloqueia as unidades selecionadas sem baixar o estoque físico. Uma inclusão bem-sucedida inicia ou renova o prazo de todos os itens ativos daquele carrinho. Ao vencer o prazo, o servidor libera as reservas e retira as unidades da compra, mantendo os produtos na listagem como itens retirados. Para comprar novamente, o cliente precisa readicioná-los.

## Referência e comportamento

| Requisito do DRS | Comportamento implementado |
| --- | --- |
| RN0032 | Revisa a disponibilidade dos itens. Uma redução do saldo ajusta a quantidade ao disponível; indisponibilidade total retira o item. O cliente recebe um aviso e precisa conferir novamente o pagamento quando o total é alterado. |
| RN0044 | Bloqueia as unidades pelo prazo parametrizado, contado da última inclusão bem-sucedida. Apresenta o aviso a partir dos cinco minutos anteriores ao vencimento. |
| RN0045 | No vencimento, libera os bloqueios e retira todas as unidades dos produtos atingidos, mantendo seus registros na listagem. Uma nova inclusão permite reativar o produto com a quantidade solicitada. |
| RNF0042 | Mantém os itens retirados visíveis e impede finalizar uma compra sem itens ativos. O prazo e os avisos são apresentados no carrinho e no checkout. |
| RN0028 / RF0053 | Aprovação converte a reserva em uma única baixa física; reprovação libera o bloqueio sem baixar o estoque. |
| RNF0012 | Registra as alterações com data, hora, responsável e dados anteriores/posteriores, inclusive quando executadas pela manutenção automática. |

Os requisitos do DRS são a referência normativa. O prazo inicial, a granularidade do bloqueio e o tratamento do pedido pendente descritos abaixo são decisões de implementação, registradas também na seção de riscos; não são requisitos adicionais atribuídos ao professor.

## Prazo e disponibilidade

O valor inicial é **30 minutos**, configurável por `LIVRARIA_CARRINHO_PRAZO`, no formato de duração ISO 8601. `PT30M` significa trinta minutos. A configuração precisa comportar o aviso de cinco minutos; a aplicação rejeita um prazo inferior a cinco minutos como guarda técnica.

Somente **incluir unidades com sucesso** renova o prazo, inclusive acrescentar unidades de um livro já presente. Editar a quantidade, navegar, selecionar endereço ou adicionar cartão não renova. Uma tentativa de inclusão recusada também não concede outro prazo.

O catálogo distingue:

| Medida | Significado |
| --- | --- |
| Estoque físico | Exemplares existentes, ainda sem desconto pela reserva. |
| Reservado | Unidades cobertas por bloqueios vigentes de carrinhos ou pedidos em processamento. |
| Disponível | Saldo físico livre para outras reservas. Na edição do próprio carrinho, a quota já reservada por ele integra seu limite. |

O bloqueio é por **quantidade de exemplares**. Reservar dois exemplares de um livro com estoque vinte deixa dezoito disponíveis para outras compras. Não se bloqueia todo o título por uma única inclusão. Aprovar a compra reduz o físico em dois e consome sua reserva; não há um segundo desconto pelo bloqueio.

A escrita usa uma linha de controle bloqueada no banco, compartilhada pelos serviços, e bloqueios dos livros em ordem estável. Os índices e as consultas de reservas vigentes apoiam a revisão do saldo. Essa serialização evita a distribuição simultânea da mesma unidade; os limites de desempenho precisam ser avaliados no ambiente de apresentação e com volumes maiores.

## Aviso, retirada e nova inclusão

O aviso começa exatamente quando restam cinco minutos. O servidor revisa os prazos também por agendamento, com intervalo padrão de um segundo após cada rodada; a liberação não depende de o dono manter uma página aberta. As operações da compra também conferem a validade da reserva.

Na interface, o contador se atualiza a cada segundo e a consulta de acompanhamento ocorre a cada dois segundos. O relógio do servidor é a referência. O contador do navegador não concede prorrogação nem autoriza uma compra depois do prazo.

Os registros retirados preservam o produto, a quantidade anterior, o motivo e a data da retirada. Os totais consideram somente os itens ativos. Um carrinho sem itens ativos permanece visível, com a compra bloqueada. Readicionar um produto reativa a quantidade solicitada e estabelece novo prazo; os outros produtos retirados continuam no histórico.

## Pedido em processamento e pagamentos

A finalização registra **EM PROCESSAMENTO** e conserva o prazo já existente. Ela não inicia outro período de trinta minutos. Enquanto a reserva permanece válida, o pedido pendente continua bloqueando suas unidades.

Se o prazo vence antes da aprovação, o pedido recebe a marca técnica `reservaExpirada`. Seus itens, valores e pagamentos registrados são preservados, e o status continua **EM PROCESSAMENTO**: não foi criado um status de cancelamento. A validação verifica o prazo antes e depois do retorno da operadora, impedindo uma baixa tardia mesmo que o tempo tenha acabado durante essa consulta.

A expiração devolve somente cupons de troca cujo vínculo de utilização pertence ao próprio pedido. O cupom gerado por diferença permanece indisponível. Se um crédito legado já foi convertido, utilizado ou apresenta origem divergente, o caso exige conferência e não recebe devolução automática que possa duplicar o crédito.

Aprovação e reprovação permanecem idempotentes. Aprovar consome a reserva e baixa o físico uma vez; reprovar libera o bloqueio e preserva o estoque. Consultar ou reenviar uma operação concluída não recria reservas nem repete a baixa.

## Registros anteriores ao incremento

Carrinhos abertos sem os metadados de prazo passam por revisão de disponibilidade na primeira recuperação. Suas unidades são ajustadas ao saldo livre, sem retirar a quota de quem já possuía uma reserva válida. Alterações que afetem o total invalidam a seleção anterior de cartões e cupons para nova conferência.

Pedidos pendentes antigos não recebem uma reserva retroativa apenas por serem consultados. Combinações inconsistentes de flags e datas impedem a aprovação e exigem conferência. A recuperação de metadados de um carrinho aberto não constitui prova de que havia uma reserva válida no passado.

## Executar os testes

Os testes de fronteira usam o mesmo serviço de reservas com um `Clock` congelado e controlável. O perfil especial precisa ser solicitado explicitamente e só funciona com o banco de testes em memória. Não utilize a base em arquivo para essa demonstração.

Primeiro terminal, na raiz do projeto:

```powershell
$env:LIVRARIA_CARRINHO_PRAZO = 'PT30M'
.\scripts\iniciar-clientes.ps1 -Testes -Reservas
```

Esse comando ativa `e2e,reservas-e2e` na porta 8081. O relógio fica congelado entre os avanços explícitos, permitindo testar 24min59s, 25min, 29min59s e 30min sem esperar meia hora em cada cenário. Os avanços se acumulam durante a execução; cada teste cria seus próprios dados.

Aguarde a inicialização do Spring Boot e mantenha esse terminal aberto. Se outro servidor já estiver usando 8081, encerre-o com `Ctrl+C` antes de iniciar este. Reiniciar o servidor especial recria somente a base em memória e reinicia o relógio de testes.

Segundo terminal:

```powershell
npm ci
npm run test:e2e:reservas
```

Para executar as cinco suítes, incluindo os testes temporais:

```powershell
npm run test:e2e:completo
```

Para abrir o executor e selecionar `reservas.cy.js`, use `npm run test:e2e:abrir`, mantendo o servidor especial em execução. Se o terminal tiver `ELECTRON_RUN_AS_NODE`, remova apenas essa variável antes de iniciar o Cypress, conforme o README.

| Servidor | Comando Cypress | Escopo |
| --- | --- | --- |
| `-Testes` | `npm run test:e2e` | Regressão das quatro suítes anteriores: 74 cenários. |
| `-Testes -Reservas` | `npm run test:e2e:reservas` | Dez cenários novos de reservas. |
| `-Testes -Reservas` | `npm run test:e2e:completo` | Cinco suítes: 84 cenários previstos. |

O comando de regressão anterior permanece compatível com `-Testes`. A suíte de reservas e a execução completa precisam do perfil adicional; não devem ser executadas contra o servidor comum ou somente `e2e`.

No perfil especial, o contador não consome tempo por conta própria: a suíte avança o relógio pelos endpoints de apoio. Para acompanhar a passagem natural do tempo pela interface, inicie a aplicação com `-Testes` sem `-Reservas`; nesse caso, selecione apenas as suítes anteriores ou use `npm run test:e2e`.

Os únicos endpoints de apoio temporal são `GET /__testes/relogio` e `POST /__testes/relogio/avancar`, com corpo JSON como `{ "segundos": 1500 }`. Eles existem somente com **ambos** os perfis `e2e` e `reservas-e2e`, e a inicialização exige H2 em memória. O POST apenas avança o relógio: não cria itens, não modifica estoque e não define resultados. Os serviços e o agendador processam os efeitos reais. O ambiente comum e o perfil `e2e` isolado não expõem esses endpoints.

Testes Java complementares:

```powershell
.\scripts\maven-cliente.ps1 test
```

## Cobertura e evidências da execução

<!-- Intervenção: registra somente resultados comprovados pelos relatórios arquivados, distinguindo as duas rodadas Cypress. -->
A suíte `reservas.cy.js` especifica dez cenários:

1. Duas sessões disputam unidades e uma inclusão acima do saldo livre é recusada.
2. Reduzir a quantidade ou remover o item libera a reserva, preservando o físico.
3. A última inclusão renova o prazo de todos os itens; edição e navegação preservam o vencimento.
4. O aviso aparece na fronteira de cinco minutos antes do vencimento.
5. A expiração aos trinta minutos retira as unidades, preserva a listagem e bloqueia a compra.
6. Readicionar um produto cria nova reserva e permite comprar os itens reativados.
7. Outra sessão recupera o saldo vencido sem uma visita do dono ao carrinho.
8. Finalização preserva o prazo; aprovação converte a reserva em baixa uma única vez.
9. Reprovação libera unidades e o cupom próprio sem repetir efeitos.
10. Expiração do pedido pendente preserva seu snapshot, impede aprovação tardia e devolve somente o crédito original elegível.

`ReservaCarrinhoServiceTests.java` contém 24 testes para disponibilidade, concorrência, ajustes automáticos da RN0032, aviso, expiração, registros legados, pagamentos e auditoria. A cobertura inclui a atualização do saldo de um pedido legado após uma entrada concorrente em estoque. O ajuste por redução externa de estoque é verificado no nível Java, pois a interface atual não oferece uma operação de redução física para essa preparação. Não foi criado um endpoint para adulterar o estoque dos testes.

Verificação em **19/10/2026: 92 testes Java e 84 cenários Cypress aprovados**, sem falhas, erros ou casos ignorados. Os testes Java incluem os 24 específicos de reservas. O Cypress foi executado em duas rodadas com o mesmo executável e a mesma base isolada: dez cenários de reservas e 74 de regressão (45 de clientes, sete de entregas, sete de pagamento e quinze de pedidos). Os registros de 18/10/2026 permanecem históricos dos incrementos anteriores.

As evidências estão arquivadas em `output/testes/reservas-19-10/`: [resumo da validação](../output/testes/reservas-19-10/resumo-validacao.json), [relatório Cypress consolidado](../output/testes/reservas-19-10/resultado-cypress-final.json) e [vídeo dos dez cenários de reservas](../output/testes/reservas-19-10/reservas.cy.js.mp4). A pasta também contém os dois relatórios Cypress originais, os relatórios Java, os vídeos da regressão e as capturas da demonstração. O consolidado identifica suas duas fontes; não representa uma única rodada de 84 casos.

## Riscos e pontos para comunicar ao professor

| Ponto | Interpretação adotada e limite |
| --- | --- |
| Valor do prazo total | O DRS fixa a antecedência do aviso, mas o valor inicial de trinta minutos é uma escolha parametrizada da aplicação. Confirmar o prazo esperado para apresentação. |
| Unidades ou título inteiro | O bloqueio recai sobre os exemplares solicitados, permitindo reservar o saldo restante do mesmo livro em outro carrinho. Comunicar essa leitura da granularidade do bloqueio. |
| Renovação pela última inclusão | Apenas uma inclusão bem-sucedida renova todos os itens; editar quantidade, endereço ou pagamento não renova. Apresentar explicitamente essa distinção para evitar tratar edição como nova inclusão. |
| Pedido pendente vencido | A implementação preserva EM PROCESSAMENTO, registra a expiração, impede aprovação tardia e libera os bloqueios. O DRS não estabelece um novo status para essa situação. |
| Cupons do pedido vencido | A devolução limita-se aos cupons de troca vinculados ao próprio pedido; a diferença continua bloqueada. Crédito legado convertido ou com origem divergente exige conferência antes de qualquer devolução. |
| Dados antigos sem prazo | A revisão atual de um carrinho aberto pode recuperar metadados e ajustar seu pagamento; não comprova bloqueio histórico. Pedido pendente com flags incoerentes não recebe autorização automática ou reserva retroativa. |
| Escala e tempo de resposta | A trava compartilhada protege a consistência, mas também serializa escritas. Resultados no H2 local não substituem avaliação de RNF0011 com volumes e concorrência definidos para outro ambiente. |

Essas interpretações devem ser comunicadas ao professor como ambiguidades ou decisões necessárias da implementação. Não há, neste documento, registro de que tenham sido confirmadas por ele. Trocas e devoluções continuam fora deste incremento; sua implementação precisa de cobertura própria para o caso de uso de vendas completo.
