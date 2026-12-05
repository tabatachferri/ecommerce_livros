# Chatbot de recomendação — RNF0044

## Escopo e rastreabilidade

Esta conferência usa a orientação do professor transcrita no pedido. O DRS integral não foi fornecido nesta etapa; não se presume aprovação de outros requisitos não examinados.

| Cenário do professor | Implementação e comprovação |
|---|---|
| 1. Integração e escolha | `IaLocalOllama`: chamada real ao Ollama, modelo Qwen2.5-1.5B-Instruct ajustado com LoRA. Modelo-base público com licença Apache 2.0, suporte a português e tamanho compatível com execução local quantizada. GPU gratuita do Kaggle usada só no ajuste. |
| 2. Personalização | `ChatbotDadosService`: preferências declaradas, interesses escritos e compras ENTREGUE do cliente autenticado. Não confunde compras pendentes com concluídas. |
| 3. Dois históricos | Contas acadêmicas Ana Tecnologia e Bruno Literatura, com compras distintas de livros reais feitas pelos serviços de venda, pagamento simulado, despacho e entrega. |
| 4. Busca | Pergunta livre pelo chat, catálogo com autores, categorias, preço e sinopse resumida. Nenhuma resposta fixa substitui a IA. |
| 5. Dúvidas | Modelo generativo responde livremente; fatos do catálogo atual têm prioridade e incertezas devem ser admitidas. |
| 6. Conteúdos relevantes | Sugestões de temas e sequência de leitura no próprio chat, sem novo canal ou recomendação fora dele. |
| 7. Feedback | Útil/não útil e correção opcional persistidos em `feedback_chat`, vinculados à mensagem e ao cliente. Avaliação alheia é recusada. |
| 8. Ajuste e continuidade | Exportação dos dados reais, revisão das correções, SFT/LoRA, hashes antes/depois dos adaptadores, comparação em perguntas separadas, GGUF e importação no Ollama. Novos dados exigem nova exportação, revisão e versão do modelo. |

## Preferências e acesso

O cliente marca categorias e informa interesses opcionalmente. A escolha explícita evita adivinhar gostos, permite correções e fica persistida. O histórico complementa essas declarações. O uso de ENTREGUE é a decisão desta implementação para compras concluídas, não uma exigência nova atribuída ao RNF0044.

O chat exige e-mail e senha de cliente ativo, verificados pelo hash PBKDF2 já usado no cadastro. O seletor do carrinho não autentica nem muda a identidade do chat. Sessões administrativas não usam o chat; a exportação continua restrita à administração. Há CSRF, isolamento de avaliações e escape do texto gerado.

## Massa acadêmica e preços

`catalogo-chatbot-real.json` registra ISBN, fontes e preços de referência consultados em 24/11/2026. Valores podem mudar nas editoras. Sinopses foram resumidas para o projeto, sem reprodução integral dos textos editoriais. Custos de entrada foram derivados para reproduzir o preço de venda pela regra de margem; não são cotações reais de fornecedores. Quantidades de estoque, medidas logísticas e compras são acadêmicas. Não houve aquisição ou cobrança financeira real.

Os três livros antigos de demonstração e seus pedidos permanecem preservados. A carga `carga-chatbot` é explícita, transacional, auditada e idempotente. Não fabrica avaliações de usuários.

Contas sintéticas de apresentação, senha **Chatbot@2026**:

- `ana.chatbot@livraria.example`: compra de Curso Intensivo de Python.
- `bruno.chatbot@livraria.example`: compra de 1984.

As credenciais são exclusivas da massa acadêmica. Nenhuma senha anterior foi redefinida.

## O que constitui treinamento

Enviar compras e preferências no prompt mantém os fatos atualizados, mas não comprova ajuste fino. A evidência do ajuste está no relatório: modelo-base, revisão, versões das bibliotecas, origem dos exemplos, IDs das avaliações, hashes dos dados e dos adaptadores, métricas, horários e hash do GGUF final.

Exemplos derivados do catálogo e das vendas são identificados como sintéticos. Avaliações negativas preservam o erro original; o texto rejeitado não é usado como resposta correta. Correções propostas são revisadas e o responsável é identificado, sem chamar revisão assistida de revisão humana. Perguntas de verificação ficam separadas das perguntas de treino, embora usem a mesma pequena base acadêmica. Isso não comprova generalização para toda pergunta possível.

## Incorporar novas vendas e feedbacks

1. Usar o chat e registrar avaliações; realizar novas compras pela loja.
2. Exportar novamente em `/admin/chatbot/dados-treinamento` com sessão administrativa.
3. Preparar o notebook com a nova exportação, conferir origens e revisar correções.
4. Executar novo ajuste, conferir mudança dos adaptadores e comparar respostas antes/depois.
5. Converter, verificar o SHA-256, importar com novo nome de modelo e testar antes de ativar.

Salvar um voto não altera imediatamente os pesos. A atualização é por ciclos versionados e revisados; preservar o modelo anterior permite voltar à versão validada.

## Apresentação

Iniciar com `scripts/iniciar-chatbot.ps1`, após instalar o GGUF ajustado. Abrir `http://localhost:8080/chatbot`, entrar como Ana, declarar Tecnologia, pedir uma novidade e conferir que Python já foi comprado. Sair e entrar como Bruno, declarar Literatura, pedir novidade e conferir a diferença. Fazer perguntas livres, avaliar respostas e mostrar o registro PostgreSQL e o relatório de treinamento.

Testes funcionais: `scripts/testar-chatbot.ps1` (Chrome) ou `scripts/testar-chatbot.ps1 -Abrir` (interface Cypress). O teste exige modelo com nome `livraria-hf...`, usa a integração real e não simula respostas. O relatório e o hash do modelo são necessários adicionalmente: renomear um modelo-base não prova treinamento.

Testes Java de persistência e acesso validam regras e contratos; não comprovam qualidade de geração. Avaliações criadas pelo Cypress são identificadas como testes técnicos e não representam opinião humana.

## Estado da entrega

Consultar `output/chatbot/estado-entrega.json` e os relatórios de execução. Não apresentar a entrega como concluída enquanto o ajuste, a importação e os testes com o modelo final estiverem pendentes. A IA pode errar; a demonstração deve incluir perguntas livres e inspeção humana das respostas.

## Conferência de fatos nas respostas

O ajuste fino continua sendo o modelo livraria-hf-v1 importado do Kaggle. A recuperação seleciona títulos pertinentes à pergunta, preservando as compras reais do cliente. Nas recomendações, a IA seleciona um ID permitido; o servidor apresenta título, autoria, sinopse e compras verificadas. Nas buscas, a resposta estruturada deve conter todos os IDs recuperados. Nas sequências de estudo, a IA escolhe e ordena assuntos presentes nas sinopses. Perguntas abertas, como o tema de um livro, continuam com geração de texto livre.

Essas verificações complementam o ajuste fino; não são um novo treinamento nem comprovam acerto em toda pergunta possível. Dados de compras não são inferidos de frases produzidas pelo modelo. Os testes de navegador não simulam respostas da IA.

Para repetir no navegador usado na validação, com a aplicação iniciada: scripts/testar-chatbot.ps1 -Navegador electron. O Chrome permanece uma opção; houve falha interna de URL no executor Chrome desta sessão.

Validação em 29/11/2026: 8 testes Cypress aprovados com PostgreSQL e livraria-hf-v1 reais, no Electron. Os 13 testes de preparação do contexto e validação de fatos também passaram. A instância da pessoa apresentadora precisa ser reiniciada; permanece pendente a conferência manual com um cliente novo.
