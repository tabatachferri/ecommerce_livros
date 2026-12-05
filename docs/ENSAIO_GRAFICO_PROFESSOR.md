# Conferência para apresentação do gráfico

Ensaio de 02/11/2026 com Windows PowerShell 5.1 e Cypress 16.1, navegador Electron visível. Execução final: **11 testes aprovados, nenhuma falha, nenhum ignorado**, em aproximadamente 57 segundos, além da preparação do ambiente.

Também passaram os **22 testes Java** de `AcessoAdministradorTests` e `HistoricoVendasServiceTests`, cobrindo autorização e filtros após a alteração no conversor JSON.

Banco verificado pela suíte: PostgreSQL 18.6, `livraria_grafico_e2e`, com 12 pedidos iniciais. A aplicação de testes usa a porta 8082 e o banco de testes usa a porta 55432. A aplicação principal respondeu HTTP 200 na porta 8080 durante a conferência.

## Roteiro mínimo do professor

| Cenário | Resultado comprovado |
| --- | --- |
| 1. Categoria em um período | Aprovado; valores comparados com uma consulta SQL independente no PostgreSQL |
| 2. Comparação de categorias | Aprovado; comparação simultânea de Literatura, Tecnologia e História |
| 3. Gráfico de linhas | Aprovado; mês/ano, reais, linhas de cores distintas, legenda inferior e tooltip |
| 4. Alteração do período | Aprovado; novos resultados sem conservar os valores anteriores |
| 5. Exclusão de outros estados | Aprovado; somente ENTREGUE entra na soma |
| 6. Compra passa a ENTREGUE | Aprovado; confirmação pela funcionalidade de entrega e nova consulta atualizada |
| 7. Acesso administrativo | Aprovado; acesso permitido ao administrador e negado ao anônimo/contexto de cliente |
| 8. Consulta em até 1 segundo | Aprovado; primeira consulta e dez consultas adicionais dentro de 1.000 ms |

Os outros três testes verificam filtros inválidos, limites inclusivos das datas e períodos sem vendas. RF0055, RNF0043 e RNF0011 são as referências principais do enunciado; os requisitos relacionados do DRS e os critérios de cálculo estão em [ENTREGA_GRAFICO_VENDAS.md](ENTREGA_GRAFICO_VENDAS.md).

## Desempenho e ajuste efetuado

Na primeira execução visível, a primeira consulta excedeu um segundo. A medição detalhada localizou a maior parcela na resposta HTTP, com cerca de 14 ms para desenhar o gráfico. Foi preparado um `ObjectWriter` tipado na inicialização, reutilizando os metadados de conversão dos DTOs. O formatador monetário também passou a ser reutilizado. Todas as intervenções estão comentadas no código.

Na execução final, a primeira consulta completa levou **677,5 ms**, incluindo resposta HTTP, leitura dos dados e atualização do gráfico. O maior tempo das dez consultas adicionais foi **337,5 ms**. O limite continuou em **1.000 ms**, inclusive para a primeira consulta; não foram adicionadas repetições automáticas para contornar falhas.

As consultas continuam buscando os valores atuais no PostgreSQL; a confirmação de uma nova entrega foi comprovada pela suíte. Os números de desempenho se referem a este computador e à massa descrita, sem constituir teste de carga para qualquer volume.

## Executar diante do professor

Mantenha o terminal da aplicação principal aberto e use outra aba do terminal do IntelliJ, na pasta do projeto:

```powershell
.\scripts\testar-grafico.ps1 -Visivel
```

O comando prepara a base e executa os 11 testes em sequência. A massa de testes é própria e é recriada a cada execução, para que os resultados sejam reproduzíveis. O banco principal `ecommerce_livros` da porta 5432 é preservado. Ao final, mostre o resumo com 11 testes aprovados e nenhuma falha.

Fala sugerida: “O Cypress executa ações na interface e confere os resultados com o PostgreSQL. Os testes demonstram os oito cenários solicitados para a análise de vendas por categoria, incluindo a consulta em até um segundo.”

## Evidências

* [Resultado completo](../output/testes/grafico/resultado.json).
* [Primeira consulta detalhada](../output/testes/grafico/primeira-consulta.json).
* [Dez consultas medidas](../output/testes/grafico/tempos.json).
* [Identificação do PostgreSQL](../output/testes/grafico/ambiente.json).
* [Captura do gráfico](../output/testes/grafico/screenshots/grafico.cy.js/RNF0043-comparacao-linhas.png).
* [Vídeo dos testes](../output/testes/grafico/videos/grafico.cy.js.mp4).
