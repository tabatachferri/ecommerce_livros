# Análise do histórico de vendas por categoria

Esta entrega substitui o protótipo com números fixos por uma consulta dos pedidos reais. O acesso está em `/admin/grafico`, com login administrativo em `/admin/acesso`. A consulta não precisa de conexão externa para desenhar o gráfico: JavaScript e SVG são locais.

## Referências e rastreabilidade

Referência normativa: DRS_LES_2_2026, RF0055, RF0056, RF0057, RNF0043, RNF0044 do grupo Análise, RNF0045, RNF0046 e RNF0011. O enunciado desta atividade restringe a comparação a categorias, o perfil a administrador, a periodicidade a mês/ano e o estado a ENTREGUE. Não foram acrescentados exportação, previsão, indicadores adicionais ou recomendação de IA.

| Cenário solicitado | Teste em grafico.cy.js | Evidência |
| --- | --- | --- |
| 1 Uma categoria por período | cenário 1 | Valores da interface confrontados com SQL independente no PostgreSQL |
| 2 Duas ou mais categorias | cenário 2 | Literatura, Tecnologia e História e meses sem venda |
| 3 Linhas, reais e mês/ano | cenário 3 | SVG com polylines, pontos, eixos, cores diferentes e legenda |
| 4 Alterar início ou fim | cenário 4 | Novas séries sem dados antigos |
| 5 Outros estados excluídos | cenário 5 | EM PROCESSAMENTO, APROVADA, REPROVADA e EM TRANSPORTE não somados |
| 6 Nova entrega refletida | cenário 6 | Botão real de confirmação da entrega e nova consulta, sem cache |
| 7 Acesso administrativo | cenário 7 | Página e endpoint negados a anônimo e contexto de cliente, permitidos após login |
| 8 Até um segundo | cenário 8 e primeira consulta | Tempos HTTP mais atualização do gráfico gravados em milissegundos |

Há cenários adicionais para datas invertidas, ausência de categorias, data malformada, limites inclusivos e ausência de vendas. Os testes Java complementam a validação dos filtros e das séries, inclusive a virada de ano.

RF0056 corresponde à validação e alteração do período (cenário 4 e validações); RF0057 à seleção simultânea (cenário 2). RNF0044 de Análise corresponde à escala automática e formatação BRL; RNF0045 à legenda inferior; RNF0046 ao tooltip exato por ponto (cenário 3).

Atenção à inconsistência do DRS: RNF0044 também aparece no grupo de recomendação com IA. Nesta entrega, a referência é exclusivamente **RNF0044 do grupo Análise**, formatação monetária. RF0058, exportação, consta no documento mas foi expressamente excluído pelo enunciado da atividade. Esses pontos devem ser apresentados ao professor sem renumerar requisitos.

## Decisões que precisam ser explicadas ao professor

O DRS e o enunciado não especificam qual timestamp usar, como atribuir frete a categorias, nem como classificar livros com várias categorias. As decisões abaixo são critérios de implementação, não novos RFs ou RNs. Devem ser confirmadas com o professor se ele pretender outro cálculo.

* Período e mês usam a **data da compra** (`pedido_compra.data_hora`). Início e fim incluem todo o dia; a SQL usa início inclusivo e início do dia seguinte ao fim exclusivo. O estado considerado é o atual, exatamente ENTREGUE.
* Valor por categoria é a soma de **quantidade × preço unitário registrado na compra**. Não inclui frete e não trata cupom como desconto no preço histórico do produto. O total de um pedido com frete não é atribuído integralmente a cada categoria.
* Um livro em várias categorias participa integralmente de cada uma delas. As séries são comparáveis, mas podem se sobrepor; somá-las não representa necessariamente o total geral da loja. Não foi criado rateio arbitrário.
* As categorias passam a ser registradas nos itens quando a compra é finalizada. Pedidos antigos que não tinham essa informação recebem as categorias atualmente cadastradas no livro, em carga idempotente. Isso não recupera uma classificação histórica perdida; pedidos legados sem livro/categoria precisam de conferência.
* Meses sem vendas ficam com zero. Uma consulta válida sem resultados apresenta uma mensagem explícita e as séries zeradas.
* O cenário de mudança de estado confirma a entrega dentro do período consultado. Ele executa a funcionalidade real de entrega, sem alterar status por SQL ou por endpoint de testes.

## Executar no banco persistente

No terminal PowerShell do IntelliJ, na raiz do projeto:

```powershell
.\scripts\iniciar-grafico.ps1
```

O script solicita localmente a senha do PostgreSQL e as credenciais administrativas se não estiverem configuradas na sessão. A conta administrativa da aplicação é diferente da conta `postgres` do SGBD. Acesse `http://localhost:8080/admin/acesso`, entre com as credenciais informadas e abra `http://localhost:8080/admin/grafico`.

Se for necessário cadastrar novas vendas para ensaio com operadora simulada, use a opção explícita:

```powershell
.\scripts\iniciar-grafico.ps1 -Demonstracao
```

Esse perfil não faz cobranças reais. Não executa a carga histórica de testes no banco `ecommerce_livros`.

## Demonstração automática com um comando

```powershell
.\scripts\testar-grafico.ps1 -Visivel
```

O comando compila, prepara um cluster PostgreSQL de teste em `tmp/grafico-postgres/data`, porta 55432, cria exclusivamente o banco `livraria_grafico_e2e`, inicia a aplicação na porta 8082 e executa somente `grafico.cy.js`. Não usa o banco pessoal da porta 5432 nem a suíte geral de clientes/vendas. A autenticação trust é exclusiva desse cluster de dados sintéticos, limitado ao endereço 127.0.0.1. Não é uma configuração para produção.

O banco desse cluster é recriado a cada execução para tornar a massa reproduzível. Não copie essa preparação para o banco pessoal. O script encerra seus próprios processos ao terminar. O cluster instalado como serviço do Windows permanece funcionando.

Para abrir o ambiente de ensaio e inspecionar as tabelas antes de encerrá-lo:

```powershell
.\scripts\testar-grafico.ps1 -SomentePreparar
```

Conta sintética exclusiva desse ambiente: `admin.hf`, senha `Entrega@2026`. O relatório fica em `output/testes/grafico/resultado.json`, os tempos em `tempos.json`, a identificação do PostgreSQL em `ambiente.json`, além dos vídeos e capturas nas subpastas próprias.

## Origem da massa de dados

A carga é habilitada somente por `grafico-e2e` e recusa qualquer URL que não seja PostgreSQL local com banco `livraria_grafico_e2e`. Os livros e entradas são criados com CompraService; as compras percorrem carrinho, endereço, cartão e finalização; os estados são alcançados com PagamentoService e EntregaService. Somente as datas da compra e de seu histórico são ajustadas para representar meses anteriores. Não há rotas HTTP para alterar data ou status artificialmente.

São 12 pedidos de várias datas, com produtos a R$ 12, R$ 18 e R$ 24. Entre janeiro e março de 2026, antes da nova entrega, a soma dos produtos ENTREGUE é:

| Categoria | Janeiro | Fevereiro | Março |
| --- | ---: | ---: | ---: |
| Literatura | 36,00 | 48,00 | 0,00 |
| Tecnologia | 36,00 | 0,00 | 54,00 |
| História | 0,00 | 0,00 | 48,00 |

Há compras de outros estados, além de vendas fora desse intervalo. O cenário 6 confirma uma entrega de R$ 12 em produtos, e a consulta seguinte passa a mostrar R$ 12 em Literatura em março. O SQL de referência é executado diretamente pelo psql, não pelo serviço que alimenta o gráfico.

## Onde explicar o código

* `AdminGraficoController`: recebe datas e categorias e retorna os dados da consulta.
* `AcessoAdministradorConfig`: exige a sessão administrativa na página e na consulta JSON.
* `HistoricoVendasService`: valida os filtros e monta meses e séries, completando zero.
* `HistoricoVendasRepository`: executa agregação SQL parametrizada no banco.
* `ItemPedido` e `CompraService`: preservam as categorias no momento da venda.
* `historico-vendas.js`: desenha linhas, eixos, cores e legenda e mede o tempo no navegador.

RNF0011 recebe suporte de consulta agregada no banco e índices em status/data, pedido dos itens e categoria/item. Os testes registram o tempo da consulta e atualização do gráfico com a massa e o ambiente executados. Esses resultados não garantem um SLA universal para qualquer volume, rede ou intervalo; testes de carga e volumes representativos continuam necessários para uma afirmação geral.

Referências técnicas: [Spring JdbcClient](https://docs.spring.io/spring-framework/reference/data-access/jdbc/core.html) e [índices compostos do PostgreSQL](https://www.postgresql.org/docs/current/indexes-multicolumn.html).
