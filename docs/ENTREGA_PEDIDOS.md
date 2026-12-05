# Entrega: criação de pedido

Referência: `DRS_LES_2_2026.docx`, versão fornecida pela aluna, e o escopo específico desta atividade. O código contém comentários nas intervenções.

## Executar e demonstrar

1. Pare a versão anterior da aplicação com `Ctrl+C` no terminal que a executa. Feche esse servidor antes de recompilar, pois o Windows pode bloquear o arquivo JAR em uso.
2. Na raiz do projeto, execute `./scripts/iniciar-clientes.ps1 -Testes` no PowerShell. Aguarde a mensagem de inicialização. O perfil `e2e` usa a porta 8081 e um banco em memória separado.
3. Em outro terminal, execute `npm run test:e2e:abrir`. Escolha E2E Testing, o navegador e **pedidos.cy.js**.
4. Para registrar relatório e vídeo sem o executor interativo, execute `npm run test:e2e:pedidos`. As evidências ficam em `output/testes`.
5. `npm run test:e2e` executa as duas suítes, clientes e pedidos. Os nomes dos testes indicam os requisitos demonstrados.

Os testes cadastram cliente, endereços, cartões, livros e entradas em estoque pelas funcionalidades de interface antes das compras. Os cupons têm carga prévia, conforme exceção do enunciado. A suíte consulta os cupons disponíveis para escolher um lote ainda não consumido. Após 50 execuções que consumam todos os lotes, reinicie somente o servidor de testes para recriar a base em memória.

O comando de inicialização configura um caminho temporário curto dentro de `tmp/jvm`. Isso evita a falha de criação de sockets internos do Java em ambientes Windows com caminho temporário longo. O banco persistente normal continua em `data`.

Validação concluída em 14/10/2026: **15 testes Cypress de pedidos e 45 de clientes aprovados**, com zero falhas e zero casos ignorados. Duração total de aproximadamente 5 minutos e 41 segundos. Os **13 testes Java** também passaram, e o executável foi gerado pelo Maven. Essas evidências correspondem ao ambiente local isolado, na porta 8181 durante a verificação; a execução padrão dos comandos acima permanece na porta 8081.

## Funcionalidades e preparação

| Endereço | Funcionalidade |
| --- | --- |
| `/admin/livros` | Cadastro de livro com os campos obrigatórios da RN0011 e grupo de precificação. |
| `/admin/estoque` | Entrada com livro, quantidade, custo, fornecedor e data, conforme RN0050. |
| `/clientes` | CRUD de clientes, endereços e cartões da entrega anterior. |
| `/livros` | Catálogo real e seleção do cliente para o contexto da demonstração local. |
| `/carrinho` | Itens, quantidades, exclusão e início da compra. |
| `/checkout` | Endereço, frete, cupons, cartões com valores individualizados e finalização. |
| `/pedido/{id}` | Confirmação consultada do pedido persistido, com status EM PROCESSAMENTO. |
| `/admin/operacoes` | Últimas 100 operações de escrita com data/hora, responsável e dados anteriores/posteriores. |

A seleção do cliente no catálogo utiliza os cadastros existentes. Ela não constitui autenticação. O projeto continua sendo uma demonstração local, com o responsável das operações identificado pela conta local quando não há principal autenticado.

O preço de venda é o maior custo unitário recebido mais a margem do grupo de precificação (RF0052/RN0051). A carga de domínios inclui os grupos Padrao (20%) e Especial (30%) e o fornecedor Distribuidora HF. Livros e entradas são criados pelas funcionalidades, sem carga fictícia de catálogo.

## Critério de frete para explicar na apresentação

O DRS exige itens e endereço como entradas, mas não fornece uma fórmula. Nesta implementação:

`frete = base do estado de entrega + R$ 2,00 × arredondarParaCima(peso total em kg)`

| Estado informado | Base |
| --- | ---: |
| SP | R$ 8,00 |
| RJ, MG ou ES | R$ 12,00 |
| Demais estados | R$ 20,00 |

O peso total soma o peso cadastrado de cada livro multiplicado pela quantidade. O catálogo informa peso em kg. Quantidades ou endereço alterados recalculam o frete no servidor. É um critério acadêmico explícito, sem cotação de transportadora.

Exemplo usado pelos testes: dois livros de 0,5 kg, com preços R$ 12,00 e R$ 18,00, entregues em SP. Peso total de 1 kg, frete de R$ 10,00 e total de R$ 40,00.

## Roteiro e rastreabilidade

| Cenário exigido | Teste e resultado esperado |
| --- | --- |
| Mais de um livro e alteração de quantidade | RF0031/RF0032/RN0031: adiciona dois livros, altera e remove item, rejeita quantidade acima do estoque e livro sem estoque. |
| Endereço e cartão cadastrados | RF0033–RF0038: seleciona dados do perfil e registra o pedido. |
| Novos dados incorporados ao perfil | RF0035/RF0036/RN0023–RN0025: cadastra durante o checkout e confere a persistência no perfil. |
| Incorporação opcional | RF0035/RF0036: usa novos dados sem aumentar a quantidade de endereços/cartões do perfil. |
| Dois cartões | RN0034: divide R$ 40,00 em R$ 20,00 por cartão. Rejeita R$ 5,00 sem cupons. |
| Cartões e cupons | RN0035: cupom de R$ 35,00 e cartão de R$ 5,00. Outro cenário combina promocional, troca e cartão. |
| Diferença em cupom de troca | RN0036: cupom de R$ 50,00 paga R$ 40,00 e gera cupom de troca de R$ 10,00 para o cliente. |
| Cupons desnecessários e promocionais | RN0033/RN0036: rejeita dois promocionais e acréscimo de cupom quando outro já cobre a compra. |
| Finalização | RF0038: consulta o pedido após recarregar a página e confere EM PROCESSAMENTO. |
| Frete | RF0034: verifica o valor e o recálculo por peso e estado. |
| Validações cadastrais | RN0023/RN0024/RN0025: endereço/cartão incompletos e bandeira desconhecida são rejeitados pelo servidor. |
| Escritas | RNF0012: auditoria sem número completo do cartão ou CVV. |
| Consulta | RNF0011: mede a resposta HTTP do catálogo aquecido, com limite de 1 segundo na base de teste. |

O teste de tempo no ambiente local não equivale a garantia de desempenho para qualquer volume de dados ou infraestrutura. A carga de demonstração e a latência da máquina influenciam o resultado.

## Regras financeiras e persistência

Os valores usam `BigDecimal` com centavos. Os totais não são aceitos do navegador: preço, subtotal, frete, crédito e saldo são calculados no servidor.

O valor integral de cada cupom selecionado entra no cálculo. Cada cartão informa sua parcela. A soma dos cartões deve ser igual ao saldo após os cupons. Sem cupons, cada cartão precisa de R$ 10,00 ou mais; com cupons, admite-se parcela positiva inferior a R$ 10,00. Se os cupons cobrem a compra inteira, não há cartão a acrescentar.

Para detectar cupom desnecessário, o sistema retira virtualmente cada cupom da seleção. Se os demais ainda cobrirem a compra, a seleção é rejeitada. Quando a seleção necessária ultrapassa o total, a diferença gera um cupom de troca pertencente ao cliente.

A finalização grava pedido, itens com preço/título da compra, endereço, parcelas, usos de cupom, crédito da diferença, transação do cliente e logs em uma transação. O carrinho recebe bloqueio durante escritas. A repetição da finalização do mesmo carrinho retorna o mesmo pedido. Cupons de troca consumidos não podem financiar outra compra. O cartão é protegido e o CVV não é persistido.

O pedido também aparece no histórico de transações do cliente com EM PROCESSAMENTO. Esse status não conta como compra efetivada no ranking da entrega anterior.

## Limites do escopo

Esta entrega termina em **EM PROCESSAMENTO**. Não inclui aceite de operadora, aprovação/reprovação, transporte/entrega, baixa no estoque, reserva/bloqueio/expiração de carrinho nem processo de troca de produtos. A geração do crédito por excesso de cupons é a RN0036 exigida nesta etapa.

Os cupons pré-carregados nos perfis `e2e` ou `demonstracao` têm códigos `DEMO-T20-1` a `DEMO-T50-50` (valores de R$ 20, 30, 35, 40 e 50) e `DEMO-P5`/`DEMO-P3` (promocionais de R$ 5 e R$ 3). São créditos acadêmicos de demonstração disponíveis na base, sem integração com operadora. O perfil padrão não recebe essa carga automaticamente.
