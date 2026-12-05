# Despacho e confirmação de entrega

Este incremento continua o pedido após a aprovação do pagamento. O administrador despacha uma venda **APROVADA**, alterando-a para **EM TRANSPORTE**, e confirma sua entrega, alterando-a para **ENTREGUE**. A consulta administrativa, a página do pedido do cliente e o histórico de transações devem apresentar o estado persistido.

## Referência e limites

| Requisito do DRS | Comportamento |
| --- | --- |
| RF0039 / RN0039 | Permitir ao administrador despachar somente uma venda aprovada, registrando EM TRANSPORTE. |
| RF0040 / RN0040 | Permitir ao administrador confirmar a entrega de uma venda em transporte, registrando ENTREGUE. |
| RNF0012 | Registrar as escritas com data, hora, responsável autenticado e os dados anteriores/posteriores. |

A ação de despacho e a confirmação são formulários POST; não existe campo para escolher arbitrariamente o próximo status. As datas das operações ficam no pedido e aparecem nas consultas. A atualização do histórico e dos registros de auditoria pertence à mesma operação de persistência. Os links antigos `/despacho` e `/admin/status` encaminham para `/admin/pedidos`.

Não foram acrescentados campos obrigatórios de rastreamento ou transportadora. Este incremento não inclui trocas, devoluções, reserva temporária ou expiração de produtos no carrinho. A validação e a baixa de estoque da etapa anterior são preservadas: o despacho e a entrega não devem gerar nova baixa.

## Acesso administrativo das novas operações

Em `/admin/acesso`, o administrador informa seu usuário e senha. A sessão administrativa e o token do formulário são conferidos no servidor antes de executar os novos comandos. Ocultar os botões é apenas a apresentação da regra; uma requisição direta sem autorização também deve ser recusada.

O escopo desta autenticação é o despacho, a confirmação de entrega e o encerramento da sessão administrativa. Ela não representa a proteção completa de todas as rotas anteriores da aplicação. O serviço de pagamento continua com a operadora sintética de demonstração nos perfis definidos no incremento anterior.

No perfil normal, configurar as variáveis `LIVRARIA_ADMIN_USUARIO` e `LIVRARIA_ADMIN_SENHA_HASH`. Para isso, executar `./scripts/configurar-admin.ps1` e iniciar a aplicação no mesmo terminal com `./scripts/iniciar-clientes.ps1`. O script solicita a senha sem exibi-la e configura somente seu hash PBKDF2, sem gravar um arquivo de credenciais. A configuração dura enquanto esse terminal estiver aberto. Sem as credenciais configuradas, a entrada administrativa não é liberada.

Nos perfis de demonstração autorizados, a credencial acadêmica permite executar os testes:

| Perfil | Usuário | Senha de demonstração |
| --- | --- | --- |
| `e2e` | `admin.hf` | `Entrega@2026` |

Os formulários de despacho, confirmação e saída usam o campo `_csrf`; o valor é emitido para a sessão e não deve ser copiado entre sessões. O responsável registrado nas novas operações é o administrador autenticado, sem aceitar a identidade de um campo do navegador.

## Roteiro

1. Criar o cliente, livros e estoque pelas funcionalidades existentes; realizar a compra até EM PROCESSAMENTO e validar o pagamento com o cartão sintético aceito.
2. Conferir que somente pedidos APROVADA oferecem **Despachar pedido** ao administrador autenticado.
3. Despachar e conferir EM TRANSPORTE, a data de despacho e a persistência após atualizar a página.
4. Consultar o pedido do cliente e o histórico de transações, conferindo o mesmo estado.
5. Confirmar a entrega e conferir ENTREGUE, a data de confirmação, a persistência e a atualização do histórico.
6. Conferir o estoque e a auditoria, incluindo o responsável administrativo; demonstrar as recusas para estado inválido, ausência de sessão e token inválido.

## Execução automatizada

As verificações Java abrangem as transições e a persistência. A suíte Cypress demonstra as ações na interface e os impedimentos de acesso. Os resultados devem ser registrados após a execução, sem presumir aprovação a partir deste roteiro.

```powershell
./scripts/maven-cliente.ps1 test
```

Para demonstrar a interface em banco isolado, iniciar a aplicação e manter esse terminal aberto:

```powershell
./scripts/iniciar-clientes.ps1 -Testes
```

Em outro terminal, abrir o Cypress e selecionar a especificação da entrega:

```powershell
npm run test:e2e:abrir
```

A execução geral continua disponível por `npm run test:e2e`. Relatórios, capturas e vídeos seguem a configuração do projeto em `output/testes`.

Para executar somente os sete cenários deste incremento, use `npm run test:e2e:entregas`. Eles conferem: ciclo completo com dois livros; ausência de administrador; senha inválida; token ausente ou incorreto; transições fora da sequência; reenvios e despacho atrasado; pedido inexistente. O caminho principal usa formulários da interface. Requisições diretas complementam a demonstração para comprovar guardas e reenvios que a tela não oferece.

Os testes Java também verificam operações concorrentes, preservação de datas e ranking, consulta do pagamento após entrega, reconciliação de histórico legado e rollback de ambas as transições quando a auditoria falha. As verificações técnicas de sessão e token protegem os requisitos de perfil administrativo; não criam novos requisitos de negócio no DRS.

## Resultado verificado em 18/10/2026

As **67 verificações Java passaram**: 17 do serviço de entrega, 11 do acesso administrativo e 39 dos módulos existentes. Nenhuma falha, erro ou caso ignorado foi registrado.

Os **74 testes Cypress passaram** em duas execuções com o mesmo executável, servidor `localhost:8181` e banco H2 em memória `entregas_final_e2e`:

| Execução | Cenários | Resultado |
| --- | --- | --- |
| Despacho e entrega | 7 | Aprovados |
| Regressão de clientes | 45 | Aprovados |
| Regressão de pagamento | 7 | Aprovados |
| Regressão de criação de pedidos | 15 | Aprovados |

O [resumo](../output/testes/entregas-18-10/resumo-validacao.json) identifica o executável, os requisitos e os limites. O [relatório consolidado](../output/testes/entregas-18-10/resultado-cypress-final.json) preserva as referências às duas rodadas originais. O [vídeo da entrega](../output/testes/entregas-18-10/entregas.cy.js.mp4) e a captura da auditoria foram arquivados antes da regressão. Esses resultados se referem ao ambiente acadêmico isolado, com a operadora simulada já identificada nas telas.

O configurador administrativo também foi verificado com uma credencial sintética temporária, incluindo a rejeição de senha fraca. A base em arquivo da aplicação não foi utilizada nem apagada pelos testes.
