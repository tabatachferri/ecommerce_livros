# Banco de dados da entrega final — Livraria HF

Revisão: 05/12/2026. PostgreSQL **18**, validado com **18.6**.

Este pacote reproduz a estrutura e a massa acadêmica da demonstração em um banco **novo**, chamado `ecommerce_livros_entrega_final`. O banco já utilizado pelo sistema, `ecommerce_livros`, não é apagado nem sobrescrito. A validação foi feita em uma cópia privada dos testes, na porta 55436; o PostgreSQL pessoal não recebeu a carga.

## Arquivos e ordem

| Arquivo | Conteúdo |
|---|---|
| `00_criar_banco.sql` | Cria o banco separado, se ainda não existir. |
| `01_tabelas.sql` | Cria 28 tabelas, sequências de identidade e verificações de campos. |
| `02_carga_demonstracao.sql` | Carrega domínios, clientes, catálogo, vendas, cupons, estoque, preferências, conversas, avaliações e objetos grandes. Usa COPY para preservar caracteres e quebras de linha. |
| `03_restricoes_indices.sql` | Aplica chaves primárias, unicidades, chaves estrangeiras e índices aos dados carregados. |
| `04_conferir.sql` | Confere massa, vínculos, sequências, sinopses e valores do gráfico, sem alterar registros. |
| `restaurar.sql` | Executa 01–04 em uma transação única. É o coordenador da restauração. |
| `preparar-banco.ps1` | Solicita a senha localmente e executa a criação e a restauração. |
| `iniciar-demonstracao.ps1` | Conecta o build do projeto ao banco novo; usa a porta 8086 por padrão. |
| `massa-demonstracao.json` | Contagens, catálogo, históricos e valores esperados da massa inicial. |
| `VALIDACAO.json` | Resultados da validação da restauração em banco isolado. |

Use **psql**, não o editor de consultas do pgAdmin, para esses arquivos: `\ir`, `\gexec` e COPY com entrada no próprio arquivo são comandos do psql.

As restrições ficam depois dos dados porque pedidos, cupons e trocas possuem referências entre si. Todos os vínculos são validados antes de confirmar a transação. Os blocos de objetos grandes também participam dessa mesma transação.

## Preparar sem alterar o banco atual

1. Extraia o pacote para uma pasta local.
2. Abra o PowerShell nessa pasta.
3. Com o PostgreSQL 18 em execução, rode:

```powershell
.\preparar-banco.ps1
```

Informe **a senha do PostgreSQL** no terminal. Ela não aparece na tela nem é gravada no pacote. O usuário padrão é `postgres`, na porta 5432. Para outra instalação:

```powershell
.\preparar-banco.ps1 -Porta 5432 -Usuario postgres -PastaPostgreSQL 'C:\Program Files\PostgreSQL\18\bin'
```

O usuário precisa de permissão para criar o banco. A carga assume um destino vazio. Se o banco separado já tiver tabelas ou dados, a execução será recusada: o pacote **não contém comandos de limpeza para apagar uma base existente**.

Para conferir novamente a massa inicial:

```powershell
.\preparar-banco.ps1 -SomenteConferir
```

Alternativa em qualquer sistema com psql 18, informando host, porta e usuário quando necessário:

```text
psql -X -U postgres -d postgres -v ON_ERROR_STOP=1 -f 00_criar_banco.sql
psql -X -U postgres -d ecommerce_livros_entrega_final -v ON_ERROR_STOP=1 -f restaurar.sql
```

Não reaplique a carga para restaurar estoque ou cupons depois de fazer novas compras: isso é uma nova situação do banco, que deve ser preservada. Para repetir um ensaio limpo, prepare outra instância isolada conforme o procedimento de testes do projeto.

## Massa incluída

- 4 clientes acadêmicos, com endereços e históricos; não são cadastros reais de compradores.
- 8 livros: 5 títulos reais e 3 títulos de demonstração. Os preços são os valores cadastrados, com referências consultadas na preparação anterior; não são preços de mercado atualizados automaticamente.
- 16 pedidos, em diferentes estados, incluindo compras entregues, aprovação, recusa, transporte e processamento.
- Cupons promocionais e de troca, inclusive lotes disponíveis para a operação manual.
- 24 mensagens de chat, 3 avaliações registradas nos testes de interface e 2 perfis de preferência.
- Histórico do ensaio com cinco produtos nas quantidades 4, 2, 1, 1 e 1, três cartões, troca parcial e recompra. Esse ensaio anterior não substitui a gravação nem comprova a variante de recompra com complemento positivo no cartão.

Origem: base acadêmica **isolada** usada nas validações de 02–03/12/2026. Na cópia de preparação, foram definidas credenciais públicas de teste e retirado o título auxiliar `Contos de Dragões (Teste)`, sem compras associadas. As conversas e avaliações históricas foram mantidas, inclusive seus contextos da época. Essa massa não substitui o conjunto de dados e os relatórios do ajuste fino realizado anteriormente.

### Contas de cliente desta cópia

Senha pública de teste das contas abaixo: **`Entrega@2026`**. Apenas hashes PBKDF2 com sal são armazenados no banco.

| Perfil | E-mail | Histórico principal |
|---|---|---|
| Ana Tecnologia | `ana.chatbot@livraria.example` | Curso Intensivo de Python |
| Bruno Literatura | `bruno.chatbot@livraria.example` | 1984 |
| Cliente do Ensaio Final | `ensaio.final@livraria.example` | Compra e troca do ensaio anterior |
| Cliente demonstração de vendas HF | `demonstracao.grafico@livraria.example` | Vendas acadêmicas que alimentam o gráfico |

O acesso administrativo **não é criado na tabela de clientes**. Configure-o pelo script do projeto ao iniciar a aplicação. As credenciais acima pertencem somente à cópia de demonstração; nenhuma senha do banco original foi alterada.

### Catálogo para a compra do vídeo

| Livro | Preço cadastrado | Quantidade no vídeo |
|---|---:|---:|
| Entendendo Algoritmos | R$ 96,00 | 4 |
| A revolução dos bichos | R$ 34,90 | 2 |
| Sapiens (Nova edição) | R$ 129,90 | 1 |
| Curso Intensivo de Python | R$ 169,00 | 1 |
| 1984 | R$ 47,90 | 1 |

Esses títulos têm saldo suficiente na massa inicial. Confira o resumo real após cada alteração. O subtotal desse exemplo é R$ 800,60; para o endereço SP e os pesos acadêmicos cadastrados, o frete é R$ 18,00 e o total é R$ 818,60. Um cupom disponível de R$ 35,00 deixa R$ 783,60 para os três cartões.

Use os cartões sintéticos `4111111111111111`, `5555555555554444` e `4012888888881881`, com bandeiras correspondentes e CVV de teste `123`. Não ocorre cobrança real. Exemplo de valores válidos: R$ 200,00, R$ 300,00 e R$ 283,60. Demonstre antes uma parcela de R$ 9,00, mantendo a soma correta e o saldo total maior que R$ 10,00, para mostrar a recusa.

Para a recompra com diferença positiva: uma unidade de Entendendo Algoritmos gera cupom de R$ 96,00 no recebimento da troca. Curso Intensivo de Python, a R$ 169,00, mais R$ 10,00 de frete SP, deixa R$ 83,00 no cartão. O cupom dessa nova troca será gerado durante o vídeo, não deve ser confundido com cupom já usado do ensaio anterior.

## Gráfico exigido

Selecione **10/11/2025 a 15/03/2026**. A implementação atual calcula produtos de pedidos **ENTREGUE**, sem frete, usando preço e categoria históricos dos itens.

| Mês | História | Literatura | Tecnologia |
|---|---:|---:|---:|
| 11/2025 | R$ 0,00 | R$ 0,00 | R$ 0,00 |
| 12/2025 | R$ 0,00 | R$ 0,00 | R$ 0,00 |
| 01/2026 | R$ 0,00 | R$ 24,00 | R$ 36,00 |
| 02/2026 | R$ 24,00 | R$ 48,00 | R$ 0,00 |
| 03/2026 até dia 15 | R$ 0,00 | R$ 12,00 | R$ 54,00 |

Total de produtos no intervalo: **R$ 198,00**. Novembro e dezembro mostram meses sem vendas, conforme o comportamento de preenchimento com zero. A venda de História em 20/03/2026 fica fora do limite final solicitado.

A divergência já documentada com RN0071/RN0074 permanece: o DRS também prevê compras aprovadas/em transporte. A carga não altera essa implementação nem conclui exportação de planilha ou limite de 1–24 meses. Se novas vendas forem datadas dentro do período, os valores deixam de ser os da massa inicial e a conferência precisa considerar essas operações.

## Abrir o sistema conectado à cópia

O código-fonte, o build e o modelo de IA são artefatos separados deste pacote de banco. Requer Java 25. Compile o projeto, se necessário, pelo comando existente:

```powershell
.\scripts\maven-cliente.ps1 '-DskipTests' package
```

Na pasta deste pacote, use o caminho do seu projeto:

```powershell
.\iniciar-demonstracao.ps1 -Projeto "$env:USERPROFILE\IdeaProjects\ecommerce-livros"
```

O script solicita a senha do PostgreSQL e, se necessário, a configuração local do administrador. Abra **http://localhost:8086/livros**. A instância antiga da porta 8080 pode continuar usando o banco anterior.

O launcher usa `spring.jpa.hibernate.ddl-auto=validate` para conferir as tabelas restauradas. Não habilita `carga-grafico` nem `carga-chatbot`, que são rotinas diferentes desta restauração. O perfil `demonstracao` mantém a operadora sintética e a carga idempotente de lotes de cupons já presentes.

Ollama deve estar em execução com o modelo ajustado `livraria-hf-v1` importado. O SQL não instala o modelo nem treina a IA. Para conferir somente telas e banco, sem respostas de IA, há a opção `-SemIA`. Não use essa opção para apresentar o chatbot como integrado.

Os cartões desta massa usam a chave acadêmica padrão definida no projeto. Mantenha essa chave apenas nessa cópia para ler os cartões sintéticos. Não troque a chave ou as configurações de criptografia de um banco que já contenha cartões reais ou dados próprios.

## Validação realizada

Foi usada uma instância privada na porta 55436. Foram conferidos: estrutura, contagens e conteúdo das 28 tabelas, sinopses/objetos grandes, chaves estrangeiras, sequências, gráfico, rollback após falha forçada, recusa de reaplicação e bloqueio de destino com outro nome. Consulte `VALIDACAO.json`.

A conferência SQL foi concluída. A abertura adicional da aplicação não foi executada nesta etapa porque a revisão automática da ferramenta ficou indisponível por limite de uso. Portanto, este relatório não atribui uma nova aprovação ao login, às telas ou às respostas da IA. A sintaxe dos dois scripts PowerShell foi conferida.

O pacote não contém o diretório físico do PostgreSQL, senhas reais, banco pessoal ou configuração de autenticação do servidor. Não foi executada carga no banco pessoal da porta 5432.
