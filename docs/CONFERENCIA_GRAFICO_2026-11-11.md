# Conferência da entrega de análise gráfica

Data da conferência: **11/11/2026**. Referências: enunciado reenviado pela aluna e DRS_LES_2_2026 disponível na pasta acadêmica do projeto.

**Resultado:** os oito cenários mínimos passaram na execução funcional automatizada. A suíte exclusiva do gráfico terminou com **11 testes aprovados, 0 falhas, 0 pendentes e 0 ignorados**. Não foi identificada funcionalidade ausente entre os itens expressos do escopo verificado. As interpretações de cálculo que o enunciado não detalha estão registradas abaixo e no último slide.

## Cobertura das orientações

| Item do professor | Implementação ou evidência | Resultado |
| --- | --- | --- |
| RF0055: datas de início e fim | Controller e Service recebem e validam as datas; cenários 1, 4 e validações | Atendido nos testes |
| RF0055: selecionar e comparar categorias | Seleção de uma ou mais categorias, soma SQL e séries mensais; cenários 1 e 2 | Atendido nos testes |
| RNF0043: gráfico de linhas | SVG com uma linha por categoria, cores distintas, mês/ano, reais e legenda; cenário 3 | Atendido nos testes |
| Acesso exclusivo do administrador | Interceptor protege página e consulta de dados; cenário 7 | Atendido nos testes |
| Somente ENTREGUE | Filtro SQL do status atual; cenário 5 | Atendido nos testes |
| Atualização depois da entrega | Confirmação pela funcionalidade real e nova consulta, sem cache de resultados; cenário 6 | Atendido nos testes |
| RNF0011: até 1 segundo | Asserção na primeira consulta e em dez consultas adicionais; cenário 8 | Atendido na massa executada |
| Massa de várias categorias e meses | 12 pedidos iniciais, Literatura, Tecnologia e História, meses diferentes e cinco estados iniciais | Conferido pela preparação e pela suíte |
| Demonstração automatizada | Comando exclusivo prepara PostgreSQL e executa grafico.cy.js com navegador visível | Executado com sucesso |

## Os oito cenários mínimos

1. Uma categoria com soma mensal comparada a SQL independente no PostgreSQL: aprovado.
2. Comparação entre três categorias: aprovado.
3. Gráfico de linhas com reais e mês/ano: aprovado.
4. Alteração de início e fim com novo resultado: aprovado.
5. Compras em outros estados excluídas: aprovado.
6. Confirmação de entrega refletida na consulta seguinte: aprovado.
7. Administrador permitido e acessos sem sessão administrativa negados: aprovado.
8. Consultas de até um segundo: aprovado.

Os três casos complementares verificam filtros inválidos, limites do período e ausência de vendas. O início e fim são inclusivos por dia. A consulta SQL utiliza início inclusivo e o início do dia seguinte ao fim como limite exclusivo.

## Resultados atuais de desempenho

* Primeira consulta completa: **663,0 ms**.
* Dez consultas seguintes: 113,9; 91,5; 180,4; 163,1; 131,2; 156,5; 157,8; 121,0; 167,5; 145,0 ms.
* Maior tempo dessas dez consultas: **180,4 ms**.
* Limite mantido nos testes: **1.000 ms**.

A medição no navegador inclui HTTP, leitura do JSON e atualização do gráfico. Esses resultados se referem à execução neste computador e à massa de 12 pedidos, sem constituir um teste de carga para qualquer volume ou rede.

## Requisitos relacionados encontrados no DRS

* RF0056: filtro de período e rejeição de fim anterior ao início.
* RF0057: seleção de uma ou mais categorias simultâneas.
* RNF0044 do grupo Análise: valores monetários brasileiros e escala automática.
* RNF0045: legenda inferior.
* RNF0046: valor exato ao passar o cursor pelo ponto.

As verificações de datas/categorias e o cenário 3 também comprovam esses comportamentos. O DRS repete o identificador **RNF0044** em uma seção de IA. A apresentação registra a duplicidade nas notas sem renumerar requisitos. A exportação RF0058 consta no DRS, mas foi excluída explicitamente pelo enunciado desta atividade.

## Critérios de implementação para alinhar com o professor

O enunciado não define qual timestamp utilizar, como ratear frete ou cupons entre categorias nem como tratar um livro com várias categorias. O código adota:

* Data da compra para o período e o mês, com status atual ENTREGUE.
* Soma de quantidade × preço histórico dos produtos, sem frete. Cupons não alteram o preço histórico do produto nessa soma.
* Participação integral do item em cada categoria registrada; as séries podem se sobrepor.

São decisões documentadas de implementação, não requisitos criados. Se o professor determinar outro cálculo, será necessária adequação. As categorias das novas compras são preservadas nos itens. Pedidos legados sem esse registro utilizam o catálogo atual para compatibilidade, o que não reconstrói uma classificação antiga perdida.

## Materiais e execução

PowerPoint atualizado: **ecommerce_livros_v7_grafico_vendas_2026-11-11.pptx**, com oito slides, tabelas e gráfico editáveis e notas de fala. O slide 6 indica o momento da demonstração.

```powershell
.\scripts\testar-grafico.ps1 -Visivel
```

O comando usa o PostgreSQL separado `livraria_grafico_e2e`, porta 55432, e a aplicação de testes na porta 8082. Ele preserva o banco principal da porta 5432. A massa é recriada antes da suíte para tornar os resultados reproduzíveis.

Evidências no projeto: `output/testes/grafico/resultado.json`, `ambiente.json`, `primeira-consulta.json`, `tempos.json`, capturas e vídeo da execução. A conferência do código não exigiu nova alteração funcional: a implementação atual passou novamente na suíte.
