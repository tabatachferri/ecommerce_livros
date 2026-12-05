# Correção e validação dos testes do chatbot

Data: 05/12/2026. Resultado final: **8 testes aprovados, 0 falhas, 0 pendências e 0 ignorados**. Duração da suíte: **6 minutos e 31 segundos**, com Electron visível, Cypress 16.1.0 e Node 24.21.0.

## Alterações aplicadas ao projeto

- `cypress.chatbot.config.js`: banco padrão `ecommerce_livros_entrega_final`, URL padrão `http://localhost:8086`, senha acadêmica `Entrega@2026`, destino SQL parametrizável e validação de IDs. As tarefas SQL permanecem somente de leitura. Erros/timeout do psql são tratados.
- `cypress/e2e/chatbot.cy.js`: utiliza a configuração da cópia, verifica o banco escolhido e o nome exato do modelo treinado. Usa `cy.env()` compatível com Cypress 16, sem registrar os valores das credenciais. Mantém os oito cenários, as verificações de conteúdo e o fluxo real de gravação de feedback.
- `scripts/testar-chatbot.ps1`: confere a URL selecionada, aceita parâmetros de banco/porta/usuário, solicita a senha do PostgreSQL sem exibi-la e restaura as variáveis anteriores ao terminar, inclusive em caso de falha.

As mudanças estão comentadas nos três arquivos. Nenhuma resposta da IA foi substituída por interceptação. Referência da API utilizada: [documentação oficial de cy.env()](https://docs.cypress.io/api/commands/env).

## Ambiente exercitado

- Aplicação Java existente, com perfis `postgres,demonstracao`, validação Hibernate do esquema e inicialização SQL automática desligada.
- URL `http://127.0.0.1:8086`.
- PostgreSQL 18.6 em `127.0.0.1:55436`, usuário acadêmico `livraria_teste`, banco `ecommerce_livros_entrega_final` previamente restaurado.
- Contas Ana/Bruno da massa, senha pública de teste `Entrega@2026`.
- Ollama real, modelo registrado nas mensagens `livraria-hf-v1`.
- O banco pessoal da porta 5432 não foi acessado nesta validação. A aplicação temporária foi encerrada depois da suíte; o serviço Ollama e a instância PostgreSQL que já estavam ativos foram preservados.

## Cenários aprovados

1. Confere massa e banco, responde autoria de Entendendo Algoritmos e verifica a versão do modelo gravada na mensagem.
2. Personaliza para Ana, reconhece Curso Intensivo de Python e recomenda Entendendo Algoritmos sem atribuir compras de outro perfil.
3. Recomenda Literatura para Bruno e reconhece sua compra de 1984.
4. Busca somente livros de Tecnologia, sem misturar outras categorias.
5. Responde sobre o tema de 1984.
6. Sugere sequência de estudo de algoritmos no chat.
7. Registra feedback útil, altera para não útil e confere o registro na mesma resposta pelo PostgreSQL.
8. Protege o acesso pessoal e impede que Ana avalie uma mensagem de Bruno.

Além da suíte real: sintaxe dos arquivos JavaScript/PowerShell conferida; contrato da configuração aprovado para destino padrão, credenciais, parâmetros alternativos e rejeição de IDs/nomes inválidos; falha de conexão HTTP testada com preservação das variáveis anteriores.

## Dados antes e depois

| Registro | Antes | Depois |
|---|---:|---:|
| Clientes | 4 | 4 |
| Livros | 8 | 8 |
| Pedidos | 16 | 16 |
| Mensagens | 24 | 32 |
| Feedbacks | 3 | 4 |

Os testes acrescentam mensagens e uma avaliação técnica identificada como automatizada, além de ajustar preferências das contas de teste e abrir carrinhos pelo login normal. Não reinicializam o banco, não apagam conversas anteriores e não executam novo treinamento. A avaliação técnica não representa uma nova avaliação humana nem altera retroativamente os dados do ajuste fino.

## Repetir na instalação comum da entrega

Com a aplicação conectada à cópia restaurada em execução na porta 8086 e PostgreSQL na porta 5432, abra outro terminal dentro de `ecommerce-livros`:

```powershell
.\scripts\testar-chatbot.ps1 -Visivel
```

Informe a senha local do PostgreSQL quando solicitado. Não é a senha de Ana/Bruno. Para outro serviço acadêmico já preparado, indique a porta e o usuário correspondentes; a execução desta validação usou:

```powershell
.\scripts\testar-chatbot.ps1 -Visivel -BaseUrl 'http://127.0.0.1:8086' -Banco ecommerce_livros_entrega_final -PortaBanco 55436 -UsuarioBanco livraria_teste
```

O executor não cria bancos nem inicia servidores. A URL HTTP e a conexão SQL precisam apontar para a mesma instalação. O script principal do README descreve como restaurar e iniciar a instalação comum. O JAR da aplicação não precisou ser recompilado: esta correção modificou apenas testes e executor.

## Evidências e limites

Este pacote inclui `validacao.json` com o ambiente, os totais e as contagens antes/depois. Relatórios brutos, logs e capturas permanecem no material de evidências separado; não são necessários para compilar. Uma primeira tentativa identificou o uso removido de `Cypress.env()`; a execução final, com `cy.env()`, aprovou os oito casos.

A aprovação abrange estes oito cenários na cópia informada. Não representa nova aprovação de todas as suítes do PPT, instalação por alguém externo, hospedagem pública ou garantia para qualquer pergunta livre.
