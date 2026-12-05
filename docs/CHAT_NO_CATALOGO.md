# Chat integrado ao catálogo

O catálogo `/livros` e a página inicial possuem o botão “Que livro ler agora?”. O painel abre sem sair da página, aceita Enter para enviar (Shift+Enter cria uma linha) e Escape para fechar. Mensagens são exibidas como texto, sem executar HTML da IA.

Visitantes podem conversar sem cadastro. O contexto usa apenas os livros ativos, sem histórico de clientes. Até três turnos anônimos ficam na sessão, sem criar clientes ou avaliações fictícias no PostgreSQL. Essas conversas não são incluídas no treinamento existente.

Clientes conectados utilizam a mesma preparação de contexto, geração e persistência já usadas no chatbot. As avaliações Útil/Não útil do painel são gravadas pelo serviço existente, que confere a autoria da mensagem. Preferências, histórico completo e correções de avaliação continuam disponíveis na página do assistente. O modelo treinado e os dados anteriores são preservados.

## Ver a alteração
Abra o Ollama. Encerre a instância antiga da aplicação com Ctrl+C e execute `./scripts/iniciar-chatbot.ps1`. Aguarde Started EcommerceLivrosApplication. Abra http://localhost:8080/livros e atualize com Ctrl+F5. Clique em “Que livro ler agora?”. Para a geração real, o modelo configurado deve estar instalado e o Ollama disponível.

## Verificação
- 13 testes Java aprovados: CatalogoChatTests, ChatbotPersistenciaTests e IaLocalOllamaContextoTests.
- Configuração de interface: cypress.painel.config.js; suíte cypress/painel/catalogo.cy.js.
- Os testes de interface usam respostas simuladas para verificar comportamento visual e erros. Não comprovam qualidade do modelo nem um novo treinamento. A API real é consultada para conferir acesso público e CSRF.
- O livro usado nas capturas é sintético e criado pela interface apenas no banco H2 isolado de testes.

Para repetir a interface, primeiro inicie o servidor isolado com `./scripts/iniciar-clientes.ps1 -Testes`. Em outro terminal:

```powershell
Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
npx.cmd cypress run --browser electron --config-file cypress.painel.config.js --config baseUrl=http://localhost:8081
```

As capturas ficam em output/testes/painel/screenshots. Não executar essa suíte contra o PostgreSQL principal: ela cadastra um livro sintético.
