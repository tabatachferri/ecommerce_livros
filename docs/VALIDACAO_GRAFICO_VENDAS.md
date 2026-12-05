# Validação da entrega — histórico de vendas por categoria

Execução concluída em 01/11/2026. Referências, decisões de cálculo e comandos estão em [ENTREGA_GRAFICO_VENDAS.md](ENTREGA_GRAFICO_VENDAS.md).

## Resultados executados

| Verificação | Resultado |
| --- | --- |
| Suíte Java completa (`scripts/maven-cliente.ps1 test`) | 126 testes, nenhuma falha, erro ou teste ignorado |
| Interface (`scripts/testar-grafico.ps1`) | 11 testes Cypress aprovados, nenhuma falha ou teste ignorado |
| Banco dos testes de interface | PostgreSQL 18.6, `livraria_grafico_e2e`, 12 pedidos iniciais |
| Desempenho de dez consultas e atualização do gráfico | Maior tempo: 77,3 ms; limite: 1.000 ms |
| Inspeção visual da captura | Linhas, eixos em reais e mês/ano, cores distintas, legenda inferior e tooltip legíveis |
| Sintaxe dos dois scripts PowerShell | Nenhum erro de análise sintática |

Os oito cenários do professor foram executados: soma dos pedidos ENTREGUE confrontada com SQL independente, comparação de categorias, gráfico de linhas, alteração do período, exclusão de outros estados, nova entrega refletida na consulta seguinte, controle de acesso e desempenho. Os testes adicionais cobrem filtros inválidos, limites de datas e ausência de vendas.

As verificações de interface foram feitas em um PostgreSQL próprio, na porta 55432, com aplicação na porta 8082. O script não executou alterações no banco pessoal `ecommerce_livros` da porta 5432. A configuração de uso persistente continua disponível pelo perfil `postgres`.

## Evidências locais

* [Resultado completo do Cypress](../output/testes/grafico/resultado.json).
* [Identificação do PostgreSQL e quantidade inicial de pedidos](../output/testes/grafico/ambiente.json).
* [Tempos individuais das dez consultas](../output/testes/grafico/tempos.json).
* [Resumo dos testes Java por classe](../output/testes/grafico/validacao-java.json).
* [Captura do gráfico](../output/testes/grafico/screenshots/grafico.cy.js/RNF0043-comparacao-linhas.png).
* [Vídeo da execução](../output/testes/grafico/videos/grafico.cy.js.mp4).

O Cypress mede consulta HTTP, leitura dos dados e atualização do SVG no ambiente local com a massa descrita. O resultado comprova esse ensaio; não representa um teste de carga para qualquer volume ou rede. A primeira consulta também possui uma asserção de até um segundo.

## Conferências para a apresentação

Execute somente `scripts/testar-grafico.ps1 -Visivel` para demonstrar esta entrega. O comando prepara novamente a massa e executa todos os casos do gráfico; não é necessário iniciar cada teste individualmente.

Explique o critério registrado: mês pela data da compra e soma de quantidade × preço histórico dos produtos, sem frete. Um livro com várias categorias participa de cada uma delas. Essas decisões tratam pontos não detalhados pelo enunciado e devem ser confirmadas com o professor se ele pretender outro cálculo. O documento de implementação também registra a duplicidade do identificador RNF0044 no DRS e a limitação das categorias recuperadas de pedidos antigos.

## Conferência de compatibilidade em 02/11/2026

O comando também foi executado no Windows PowerShell 5.1 usado pelo terminal do IntelliJ. Os 11 testes Cypress passaram, sem falhas, em 43 segundos. O maior tempo das dez consultas medidas foi 102,6 ms. Foram corrigidos o tratamento de tabelas ainda ausentes durante a inicialização e a confirmação do estado do PostgreSQL após `Start-Process`. O script foi salvo com identificação UTF-8 para manter as mensagens legíveis nessa versão do PowerShell. O banco principal da porta 5432 foi preservado.
