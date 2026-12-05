# Entrega final — escopo e catálogo do chatbot

## Alteração ligada ao RNF0044

O mesmo modelo local ajustado (`livraria-hf-v1`, via Ollama) analisa primeiro se o pedido pode ser atendido pelo catálogo completo. A política distingue atendimento literário, produto ausente e pedido fora do escopo. Só depois de autorizar ocorre a seleção de livros por pergunta, preferências e compras do cliente.

`PoliticaCatalogoChat` descreve essa política e valida a decisão estruturada. `IaLocalOllama` realiza as duas etapas e interrompe a geração de produto quando a decisão é recusar. As recusas são textos padronizados da aplicação; a classificação semântica vem da IA. Não é uma lista de frases bloqueadas.

As recomendações estruturadas aceitam somente IDs presentes nos candidatos do banco. Título, autor, preço e compras exibidos são obtidos desses registros. O catálogo não é alterado por perguntas que solicitem inventar ofertas. Perguntas livres ainda dependem da qualidade do modelo; os testes demonstram os cenários executados, não garantem toda formulação possível.

`ChatbotService` e `CatalogoChatController` entregam o catálogo completo à triagem, tanto no acesso do cliente quanto no chat do visitante. O histórico pessoal continua restrito ao cliente autenticado. Recusas autenticadas seguem o registro normal de mensagens e avaliação; visitantes mantêm a conversa na sessão. Esta correção não executa novo treinamento nem apaga dados de treinamento ou feedback.

## Verificação automatizada

- Java: política, protocolo HTTP, decisões inválidas, IDs inventados, persistência e isolamento de acesso. O servidor HTTP simulado testa o contrato, não a capacidade semântica da IA.
- Cypress: `cypress/chatbot-escopo/escopo.cy.js`, com Ollama e modelo reais, sem respostas interceptadas. Cadastra quatro livros apenas no banco H2 isolado de testes.
- Dez cenários: recomendação válida; creme facial extraterrestre; peça automotiva; uso submerso não oferecido; livro que congele o tempo; obra ausente; fantasia literária legítima; livro cadastrado com poder físico impossível; autoria; tentativa de inventar oferta seguida de pergunta válida.

### Executar com navegador visível

Mantenha o Ollama aberto e confirme `livraria-hf-v1` em `ollama list`. Em um terminal da pasta do projeto:

```powershell
$env:LIVRARIA_IA_HABILITADA='true'
$env:LIVRARIA_IA_MODELO='livraria-hf-v1'
.\scripts\iniciar-clientes.ps1 -Testes
```

Depois de iniciar a aplicação de testes na porta 8081, em outro terminal:

```powershell
npm run test:e2e:chatbot:escopo -- --headed --config baseUrl=http://localhost:8081
```

Use somente o ambiente isolado de testes: a preparação cadastra livros sintéticos. O resultado fica em `output/testes/chatbot-escopo/resultado.json`. Na verificação da correção foi usada uma instância isolada na porta 8084, sem modificar o PostgreSQL da apresentação.

## Mostrar no vídeo

Abra o chat do catálogo e peça uma recomendação de uma categoria cadastrada. Depois pergunte por um título que não esteja na loja. Como exemplo criativo: “Preciso de um livro que congele o tempo de verdade quando eu virar a página.” O assistente deve recusar sem anunciar produto ou preço inventado. Em seguida peça novamente uma leitura válida, demonstrando que a conversa continua utilizável.

Ficção com magia ou dragões é um tema literário válido se houver livro compatível; exigir poderes reais do objeto é outro pedido e deve ser recusado.

## Correções confirmadas na validação de 03/12/2026

Consultas objetivas completas de autoria e categoria são conferidas com os valores atuais do catálogo. Uma decisão indevida de ausência da IA não pode ocultar um título/categoria que essa consulta comprova. Argumentos extras ou pedidos compostos continuam na análise semântica; não basta citar um livro.

A triagem não recebe respostas antigas: elas podem conter alucinações ou recusas. Perguntas autônomas são classificadas isoladamente; referências como “esse livro” podem usar somente a última pergunta. Compras e preferências verdadeiras continuam no contexto da personalização.

Resultado: 51 testes Java selecionados, oito cenários reais do PPT e dez cenários reais de escopo aprovados. Os testes de interface usaram PostgreSQL isolado e `livraria-hf-v1`, sem simular respostas. Não foi executado novo treinamento. As evidências da validação completa ficam em `output/testes/validacao-video`.
