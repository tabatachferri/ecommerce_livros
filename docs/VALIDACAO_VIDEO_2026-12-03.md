# Validação para gravação — 02 e 03/12/2026

Este relatório registra a nova conferência. `RELATORIO_VERIFICACAO.md` preserva a auditoria original e suas falhas históricas.

## Ambientes

- Regressão das entregas anteriores: H2 isolado, porta 8084, relógio controlável para os testes de reserva.
- Ensaio contínuo e chat com IA real: PostgreSQL 18 em cluster separado, porta 55433; aplicação na porta 8085. Dados acadêmicos preparados pelos serviços existentes; não é uma cópia do PostgreSQL pessoal.
- Gráfico: executor próprio, PostgreSQL separado na porta 55432 e aplicação na porta 8082.
- Apresentação: PostgreSQL pessoal na porta 5432 e aplicação esperada na porta 8080. Instância iniciada pela usuária em 03/12 e conferida adicionalmente por HTTP, conforme seção abaixo.

## Correspondência com o PPT v8

PPT lido: `ecommerce_livros_projeto_v8.pptx`, 85 slides. Foi somente consultado.

| Slides | Cenários | Executor |
|---|---|---|
| 28–30 e 50 | Cadastro de clientes | `clientes.cy.js` (46 casos atuais) |
| 54–57 | P01–P15 | `pedidos.cy.js` |
| 58–59 | PG01–PG07 | `pagamento.cy.js` |
| 60–61 | E01–E07 | `entregas.cy.js` |
| 62–64 | R01–R10 | `reservas.cy.js` |
| 65–67 | T01–T12 | `trocas.cy.js` |
| 72–74 | Gráfico: oito cenários e três verificações adicionais | `grafico.cy.js` |
| 83 | IA: oito cenários | `chatbot.cy.js`, PostgreSQL e Ollama reais |

Os resultados datados nos slides são históricos. Na narração, distinguir a nova execução dos números de outubro/novembro. O slide 3 menciona Selenium, mas os executores atuais usam Cypress; o slide 36 identifica Cypress corretamente.

## Ajustes desta validação

- O teste do chat segue o menu que abre o painel e o link real para preferências/histórico.
- O teste de isolamento de feedback cria uma mensagem do outro cliente em vez de supor o proprietário do ID 1.
- Capturas que falhavam na composição de página longa usam a área visível. As asserções de negócio foram preservadas.
- A regressão geral separa os testes do gráfico e do chat real, que precisam de configurações PostgreSQL e tarefas SQL próprias.
- Os comandos do gráfico e do chat real usam Electron, navegador usado nesta conferência.

## Resultados

- Seis suítes de vendas e clientes: **99 aprovados, zero falhas, zero ignorados**. Execução com navegador visível, duração de 19min31s. Clientes 46, pedidos 15, pagamentos 9, entregas 7, reservas 10 e trocas 12.
- Ensaio contínuo no PostgreSQL separado: **aprovado**. Cadastro, alteração de endereço, três cartões, cinco livros reais nas quantidades exigidas, recusa de R$9, correção do pagamento, aprovação, entrega, troca de uma unidade e recompra aprovada com o cupom gerado. Pedido 15 ENTREGUE; recompra 16 APROVADA. Oráculo de leitura confirmou a persistência em `persistencia-roteiro-video.json`.
- As repetições da IA encontraram recusas indevidas por categoria/autoria e influência de recusas antigas. As correções comentadas conferem consultas objetivas completas no catálogo e retiram as respostas antigas da triagem. Compras, preferências e dados de treinamento foram preservados. **51 testes Java selecionados aprovados**, sem falhas ou ignorados.
- IA do PPT: **8 aprovados**, com PostgreSQL separado e modelo real `livraria-hf-v1`. Ana e Bruno receberam indicações coerentes e diferentes; busca, dúvidas, assuntos de estudo, persistência/revisão de feedback e isolamento de acesso passaram.
- Escopo da IA: **10 aprovados**, com o mesmo PostgreSQL e modelo reais, sem simular respostas. Inclui produto ausente, creme facial, peça automotiva, uso submerso não oferecido e o pedido criativo “Preciso de um livro que congele o tempo de verdade quando eu virar a página.” Fantasia como tema literário continuou permitida; a exigência de poderes reais foi recusada.
- Gráfico: **12 aprovados**, incluindo os 11 testes existentes e o período exato de 10/11/2025 a 15/03/2026. Primeira consulta completa: **240,4 ms**, limite de 1.000 ms. Foi usado o comando normal `scripts/testar-grafico.ps1 -Visivel`.
- **Total: 130 cenários de interface aprovados, zero falhas, zero pendentes e zero ignorados.** Os 51 testes Java selecionados são contados separadamente. Resultados finais em `output/testes/validacao-video`, dentro do projeto `ecommerce-livros`.

## Conferência da instância principal — 03/12/2026

A aplicação da porta 8080 está ativa com os perfis `postgres,demonstracao`. Foram aprovadas 17 verificações de catálogo, páginas, recursos, logins, históricos, personalização e recusas reais.

- Oito livros cadastrados. Cinco títulos reais com saldo para comprar 4, 2, 1, 1 e 1 unidades.
- Ana entra e tem Curso Intensivo de Python no histórico; a resposta real sugere Entendendo Algoritmos e reconhece a compra correta.
- Bruno entra e tem 1984 no histórico; a resposta real sugere A revolução dos bichos e reconhece a compra correta.
- As respostas identificam o modelo `livraria-hf-v1`.
- Chat público recusa o livro que congele o tempo e O Senhor dos Anéis, ausente do catálogo.
- Cupom inicial livre: **DEMO-T20-1**, de R$20. Não foi aplicado nem utilizado.
- Guia do checkout apresenta os três cartões sintéticos aprováveis: Visa 4111111111111111, Mastercard 5555555555554444 e Visa 4012888888881881; código de segurança sintético 123.
- Um livro foi incluído temporariamente na sessão de conferência para abrir o checkout e foi removido. Nenhum pedido foi finalizado, nenhum cupom gasto e nenhuma baixa de estoque efetuada. Duas mensagens de verificação foram registradas nas contas acadêmicas, sem criar avaliações nem apagar dados anteriores.

**Acesso administrativo confirmado pela usuária em 03/12/2026:** login efetuado com suas credenciais e consulta de pedidos aberta. A credencial padrão dos testes é diferente da configurada pela usuária; nenhuma senha foi alterada. As condições para iniciar a gravação estão conferidas.

As evidências desta etapa estão em `instancia-gravacao.json`. Os 130 cenários automatizados anteriores continuam sendo evidência dos ambientes isolados; estas 17 verificações são uma conferência adicional da instância principal.

## Comandos das suítes para a gravação

Execute uma suíte de cada vez, com o navegador visível. As etapas abaixo usam ambientes diferentes; o comando geral não tenta executar o chat real com a configuração H2.

1. Vendas e clientes: em um terminal, `.\scripts\iniciar-clientes.ps1 -Testes -Reservas`. Depois da inicialização, em outro terminal, `npm run test:e2e:completo -- --headed --config video=false,viewportWidth=1100,viewportHeight=700`.
2. Gráfico: `.\scripts\testar-grafico.ps1 -Visivel`. O executor agora inclui o período exato da entrega final.
3. Oito cenários de IA: com a instância PostgreSQL principal na porta 8080, `.\scripts\testar-chatbot.ps1 -Navegador electron -Visivel`. O comando solicita a senha do PostgreSQL localmente para as consultas de conferência. As contas acadêmicas Ana e Bruno e seus históricos já foram confirmados na instância principal.

Os testes visíveis foram conferidos nesta validação; o vídeo em si ainda precisa ser capturado pela usuária.

## Não confundir com a gravação

Os testes foram executados com navegador visível, mas esta conferência não é o vídeo final. Para gravar, ainda é necessário capturar a demonstração, os cenários e a explicação do código conforme o PDF.

## Código para deixar aberto no IntelliJ

1. **Venda:** `CompraController.java`, linha 159, recebe `POST /checkout/finalizar`. `CompraService.java`, linha 231, recupera o carrinho da sessão, valida endereço, cupons, valores dos cartões e disponibilidade, e persiste o pedido. `PagamentoService.java`, linha 47, registra aprovação/recusa e controla a baixa única do estoque. Criação do pedido e aprovação são etapas distintas.
2. **Entrega:** `EntregaService.java`, linhas 28 e 42, valida as transições para transporte e entrega. `TrocaService.java` controla a solicitação, o recebimento e o crédito de uma unidade ao preço histórico da compra.
3. **Gráfico:** `AdminGraficoController.java`, linha 36, recebe datas e categorias. `HistoricoVendasService.java`, linha 18, valida o período. `HistoricoVendasRepository.java`, linha 24, consulta as vendas entregues no PostgreSQL. `historico-vendas.js` apresenta as séries em SVG.
4. **IA:** `catalogo-chat.js` envia a pergunta para `CatalogoChatController.java`, linha 39. `ChatbotDadosService` recupera os fatos públicos ou os dados do próprio cliente. `IaLocalOllama.java`, linha 33, consulta o modelo local: primeiro decide o escopo com o catálogo completo; depois gera a resposta permitida. `RespostaAncoradaChat` confere os IDs e apresenta os fatos cadastrados. O LoRA foi realizado anteriormente e não é refeito a cada pergunta ou avaliação.

## Ajuste do roteiro após leitura integral do PDF

A recompra do vídeo precisa ter valor total maior que o cupom e diferença efetivamente paga no cartão. O ensaio contínuo anterior comprovou uso do crédito, mas não impôs saldo positivo nessa segunda compra; não usar esse resultado como prova dessa condição específica. A suíte de trocas também cobre recompra com cupom e diferença no cartão. No roteiro do vídeo: trocar uma unidade de Entendendo Algoritmos gera R$96; comprar Curso Intensivo de Python por R$169 mais frete deixa diferença positiva. Na entrega SP com 0,5 kg: total R$179, cupom R$96, cartão R$83. Conferir sempre o resumo real.

O PDF determina apresentação dos integrantes, PPT, operação manual, testes e explicação do código nessa ordem. Não cortar a sequência manual do cadastro até a recompra com diferença no cartão. O PPT deve refletir as tecnologias e os cenários atuais; os slides antigos trazem resultados históricos. O roteiro e as falas individuais dos 119 cenários das suítes normais estão em `docs/ROTEIRO_GRAVACAO_FINAL.txt`.
