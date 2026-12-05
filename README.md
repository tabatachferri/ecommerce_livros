# Livraria HF — instalação e execução da entrega final

Autora: Tabata Ferri • Laboratório de Engenharia de Software • Revisão: 05/12/2026.

Aplicação acadêmica de venda de livros, com cadastro de clientes, carrinho, pagamento simulado, pedidos, troca, gráfico e recomendação com IA. Este guia descreve a reprodução local em **Windows**, com **PostgreSQL persistente** e **modelo ajustado no Ollama**. Frontend e backend são servidos pela mesma aplicação Java; não existe um servidor frontend separado.

## 1. Arquivos necessários e organização

Obtenha os artefatos disponibilizados na entrega:

| Artefato | Conteúdo necessário |
|---|---|
| Código-fonte completo | `pom.xml`, `mvnw.cmd`, `.mvn/`, `src/`, `scripts/`, `package.json`, `package-lock.json`, configurações e especificações Cypress. Não basta o JAR. |
| Banco | `Banco_Dados_Entrega_Final_Tabata_Ferri.zip`, com criação, carga, conferência e scripts PowerShell. |
| IA | `IA_Modelo_Treinado_Evidencias_Tabata_Ferri.zip`: extraia a pasta `IA_Livraria_HF`, que reúne GGUF, Modelfile, relatório e evidências. |
| Evidências do ajuste | Já reunidas no ZIP da IA: dados de origem, treino revisado, verificação, respostas antes/depois, adaptadores e notebook do procedimento revisado. |
| Documentação | PPT final, DVP, UC_FATEC, plano de testes e estimativa atualizados. O vídeo é outro artefato. |

Organização deste ZIP (a pasta principal é `ecommerce-livros`):

```text
ecommerce-livros/
  README.md / configuracao.exemplo.ps1
  pom.xml / mvnw / mvnw.cmd / .mvn/
  src/main/                       # backend Java, templates, CSS e JavaScript
  src/test/                       # testes Java
  cypress/ / cypress*.config.js    # testes de navegador, incluindo o chatbot corrigido
  package.json / package-lock.json
  scripts/                        # build, execução e testes
  tools/ia/                       # preparação e notebooks de treinamento sem saídas
  banco-dados/                    # scripts e massa acadêmica de restauração
  ia/LEIA-ME.md                    # orientação sobre os arquivos de modelo separados
  ajuste-testes-chatbot/          # resumo e validação compacta dos oito testes
  CONTEUDO_DO_PACOTE.txt / SHA256SUMS.txt
```

O GGUF, o pacote completo de evidências da IA, PPT, demais documentos e vídeo são artefatos separados. Eles não estão embutidos neste ZIP de código. A pasta `ia/` pode receber os três arquivos do modelo após o download. Não foram incluídos bancos físicos, `.git`, configurações do editor, dependências, build, caches, logs, capturas ou relatórios brutos de execução. O código original e o PostgreSQL existente não foram modificados ao empacotar.

Os links públicos dos artefatos devem ser colocados no TXT de envio, com uma descrição desta organização, e conferidos sem autenticação. Este README não cria nem libera links.

## 2. Requisitos do ambiente

| Ferramenta | Versão usada / finalidade |
|---|---|
| JDK | **25**; compilação e execução. A instalação local consultada é 25.0.4.1. Java 21 não compila este projeto configurado com `release 25`. |
| Spring Boot | **4.1.1**, definido no `pom.xml`; não instalar separadamente. |
| PostgreSQL | **18**; restauração validada com **18.6**. Instalar também as ferramentas de linha de comando `psql`, `pg_dump` e `pg_restore`. |
| Maven | Usar o wrapper/helper do projeto; não exige instalação manual separada. |
| Ollama para Windows | Deve aceitar GGUF e os comandos `create`, `list` e `ps`. A versão exata do executável não foi registrada nesta revisão; conferir com `ollama --version`. |
| Node.js e npm | Somente para testes Cypress. Usar versão compatível com Cypress **16.1.0**, fixado no lockfile. Node 24 é a linha do runtime disponível nesta preparação; uma instalação nova de Node/npm ainda deve ser conferida. |
| PowerShell | Comandos escritos para Windows PowerShell 5.1. |
| Navegador | Chrome, Edge ou navegador Electron do Cypress. |

Instale as ferramentas pelos distribuidores oficiais: [Java](https://jdk.java.net/archive/), [PostgreSQL Windows](https://www.postgresql.org/download/windows/), [Ollama Windows](https://ollama.com/download/windows) e [Node.js](https://nodejs.org/en/download). Feche e reabra o terminal após instalar para atualizar o PATH.

É necessária internet para baixar ferramentas, dependências Maven/npm e os artefatos de IA inicialmente. A inferência usa o Ollama local, sem API paga. Não é necessário plano do ChatGPT, token OpenAI ou token Hugging Face para importar e usar o GGUF entregue. A IA pode executar em CPU; o tempo de resposta depende da memória e do processador. O GGUF ocupa 986.048.160 bytes, além da cópia interna do Ollama e demais arquivos. Não há medição formal de memória mínima ou garantia de resposta em um segundo.

## 3. Preparar caminhos e Java

Abra um PowerShell. Cole cada bloco na ordem, aguardando terminar. Digite os caminhos **sem aspas** quando solicitado:

```powershell
$projetoEntrega = Read-Host 'Caminho da pasta ecommerce-livros que contém pom.xml'
$bancoEntrega = Read-Host 'Caminho da pasta banco-dados extraída do ZIP'
$iaEntrega = Read-Host 'Caminho da pasta que contém o GGUF, Modelfile e relatório'
$env:JAVA_HOME = Read-Host 'Caminho da pasta do JDK 25 (sem acrescentar bin)'

Test-Path -LiteralPath (Join-Path $projetoEntrega 'pom.xml')
Test-Path -LiteralPath (Join-Path $bancoEntrega 'preparar-banco.ps1')
Test-Path -LiteralPath (Join-Path $iaEntrega 'Modelfile')
& "$env:JAVA_HOME\bin\java.exe" -version
& "$env:JAVA_HOME\bin\javac.exe" -version
```

Os três `Test-Path` devem retornar `True` e Java/javac devem mostrar versão 25. Exemplo de caminho de projeto: `C:\Users\seu-usuario\IdeaProjects\ecommerce-livros`. O caminho do JDK é o da instalação efetiva, não um caminho de outro computador. Definir `JAVA_HOME` aqui vale apenas para este terminal; repita em terminais novos.

Se o Windows bloquear a execução de scripts, após conferir a origem dos arquivos, permita somente nesta sessão:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

O arquivo acompanhante `configuracao.exemplo.ps1` documenta variáveis sem incluir senhas reais. Não existe carregamento automático de arquivo `.env` neste projeto.

## 4. Compilar o código-fonte

```powershell
Set-Location -LiteralPath $projetoEntrega
.\scripts\maven-cliente.ps1 '-DskipTests' package
Test-Path -LiteralPath '.\target\ecommerce-livros-0.0.1-SNAPSHOT.jar'
```

Esperado: `BUILD SUCCESS` e `True`. O primeiro build pode baixar dependências. `-DskipTests` apenas empacota; não representa aprovação dos testes. Não executar `spring-boot:run` sem perfil/configuração: o padrão legado usa H2 em arquivo, e não o PostgreSQL desta entrega.

## 5. Criar e restaurar o PostgreSQL

O serviço PostgreSQL 18 deve estar iniciado. Confira no aplicativo Serviços do Windows ou com:

```powershell
Get-Service -Name '*postgres*'
& 'C:\Program Files\PostgreSQL\18\bin\pg_isready.exe' -h 127.0.0.1 -p 5432
```

Esperado: serviço em execução e servidor aceitando conexões. Se instalou em outro diretório, ajuste o caminho. Ter o pgAdmin aberto não garante que o servidor esteja iniciado.

Restaure pelo script entregue, informando **a senha local do PostgreSQL**, que não é a senha do cliente:

```powershell
& (Join-Path $bancoEntrega 'preparar-banco.ps1') -Porta 5432 -Usuario postgres
```

O script solicita a senha sem exibi-la. Se as ferramentas estiverem em outro local, acrescente `-PastaPostgreSQL 'caminho\PostgreSQL\18\bin'`. O usuário precisa de permissão para criar bancos.

O destino é fixo: **`ecommerce_livros_entrega_final`**. A base anterior `ecommerce_livros` permanece preservada. O roteiro cria um banco separado e aplica tabelas, carga e restrições em transação. Não apaga tabelas existentes; recusa reaplicação em destino preenchido. Se isso ocorrer, confira a base existente antes de qualquer ação. Não remova o banco para repetir um comando sem avaliar os dados salvos.

Conferência da massa inicial:

```powershell
& (Join-Path $bancoEntrega 'preparar-banco.ps1') -SomenteConferir -Porta 5432 -Usuario postgres
```

Esperado: 28 tabelas, 4 clientes acadêmicos, 8 livros, 16 pedidos, 24 mensagens e 3 feedbacks, além dos demais registros descritos em `banco-dados/massa-demonstracao.json`. Após cadastrar, comprar ou avaliar, essas contagens podem mudar legitimamente. Consulte [instruções completas do banco](banco-dados/LEIA-ME.md).

Não cole os arquivos de restauração no Query Tool do pgAdmin: eles utilizam comandos próprios do **psql** e COPY. O pgAdmin pode ser usado depois para consultar o banco restaurado. A carga inclui objetos grandes usados pelas sinopses; não substitua este procedimento por cópias manuais de linhas.

## 6. Importar e conferir a IA treinada

Abra o aplicativo Ollama. No terminal:

```powershell
ollama --version
Invoke-RestMethod 'http://127.0.0.1:11434/api/tags'
```

Se o Ollama estiver instalado, mas o serviço não responder, execute `ollama serve` em outro terminal e deixe-o aberto. Se informar que a porta já está em uso, confira a API acima; não inicie duas instâncias na mesma porta.

Na pasta `$iaEntrega`, devem existir estes três arquivos, com estes nomes:

```text
livraria-hf-ajustado-q4_k_m.gguf
Modelfile
relatorio-treinamento.json
```

Extraia `IA_Modelo_Treinado_Evidencias_Tabata_Ferri.zip`: o GGUF, o relatório e as demais evidências já estão reunidos na pasta `IA_Livraria_HF`. Informe essa pasta como `$iaEntrega`. Não renomeie arquivos para mascarar uma ausência. O `Modelfile` deve conter `FROM ./livraria-hf-ajustado-q4_k_m.gguf`.

Importe pelo script existente, que confere o hash do GGUF contra o relatório e a alteração dos adaptadores:

```powershell
Set-Location -LiteralPath $projetoEntrega
.\scripts\importar-modelo-chatbot.ps1 -Pasta $iaEntrega
ollama list
ollama show livraria-hf-v1
```

Esperado: `success` e modelo **`livraria-hf-v1:latest`** listado. SHA-256 do GGUF conferido nesta revisão:

```text
74beca75155b40be00f9cdf604580cb11d44252eb42ca33093d6f0bb681b6f32
```

O modelo base é **Qwen/Qwen2.5-1.5B-Instruct**, ajustado com LoRA no Kaggle, fundido e convertido para GGUF Q4_K_M. Baixar apenas `qwen2.5:1.5b` não instala o ajuste realizado. A mensagem final genérica do importador cita `iniciar-chatbot.ps1`; para o banco separado desta entrega, use **o launcher da próxima seção**.

## 7. Executar e acessar a aplicação

Com banco restaurado, JAR compilado e modelo importado:

```powershell
& (Join-Path $bancoEntrega 'iniciar-demonstracao.ps1') -Projeto $projetoEntrega -Java "$env:JAVA_HOME\bin\java.exe"
```

Informe a senha do PostgreSQL e configure o usuário e a senha do administrador quando solicitado. O helper exige senha administrativa com 8–128 caracteres, maiúscula, minúscula e caractere especial, e gera o hash PBKDF2. Não há administrador universal predefinido nesta execução. Guarde suas credenciais localmente; não as inclua no material publicado.

O terminal permanece ocupado enquanto o servidor funciona. Aguarde `Started EcommerceLivrosApplication` e confira que o log informa PostgreSQL e a base `ecommerce_livros_entrega_final`.

| Acesso | Endereço local |
|---|---|
| Catálogo | <http://localhost:8086/livros> |
| Carrinho | <http://localhost:8086/carrinho> |
| Login do cliente | <http://localhost:8086/chatbot/acesso> |
| Área pessoal do chat | <http://localhost:8086/chatbot> |
| Login administrativo | <http://localhost:8086/admin/acesso> |
| Pedidos administrativos | <http://localhost:8086/admin/pedidos> |
| Trocas administrativas | <http://localhost:8086/admin/trocas> |
| Gráfico administrativo | <http://localhost:8086/admin/grafico> |

O painel de chat também abre no catálogo. Visitantes podem consultar o catálogo/chat e montar carrinho; compras e dados pessoais dependem do acesso do cliente. Contas da **cópia entregue**: `ana.chatbot@livraria.example`, `bruno.chatbot@livraria.example`, `ensaio.final@livraria.example` e `demonstracao.grafico@livraria.example`. A senha acadêmica dessas quatro contas é **`Entrega@2026`**. Não são senhas de compradores reais nem as credenciais administrativas.

Para outra porta HTTP, use `-PortaAplicacao 8087` e ajuste os endereços. Para outro serviço PostgreSQL, use `-PortaBanco` e `-UsuarioBanco`. O script preserva processos já ativos e recusa porta HTTP ocupada. A porta 8080, quando utilizada pelo roteiro antigo, pode apontar para outro banco; não misture resultados das duas instâncias.

O launcher ativa os perfis `postgres,demonstracao`, valida o esquema com `ddl-auto=validate` e desliga inicialização SQL automática. O perfil de demonstração habilita a operadora sintética e lotes idempotentes de cupons. Não acrescente os perfis de carga histórica a uma restauração já preenchida. A opção `-SemIA` serve apenas para diagnóstico das telas/banco; não demonstra integração com IA.

## 8. Conferência funcional após a instalação

Faça esta conferência antes de gravar; inicialização bem-sucedida não garante aprovação de todos os fluxos:

1. Abra o catálogo e verifique os oito livros. Crie um cliente novo, entre, altere o endereço e adicione cartões sintéticos.
2. Faça a compra com cinco títulos distintos nas quantidades **4, 2, 1, 1 e 1**. O guia do banco detalha títulos, total, cupom e divisão em três cartões. Confira sempre o total calculado na tela.
3. Demonstre uma parcela de **R$ 9,00** quando o saldo após cupons é maior que R$ 10,00; ela deve ser recusada. Depois corrija os valores e finalize. A exceção é saldo total positivo após cupom inferior a R$ 10,00, que pode ser pago em um cartão.
4. Entre como administrador, valide o pagamento, avance transporte/entrega, solicite troca de uma unidade, receba a troca e use o cupom gerado em outra compra. O pedido original permanece entregue; a troca tem seu próprio fluxo.
5. Consulte o gráfico de **10/11/2025 a 15/03/2026**. Na massa inicial, o total de produtos entregues é **R$ 198,00**, sem frete. Novas vendas nesse período podem alterar o resultado.
6. Entre como Ana, salve Tecnologia e peça: “Recomende um livro de algoritmos que ainda não comprei e diga qual livro já recebi”. Confira o histórico **Curso Intensivo de Python**, sem atribuir a Ana compras de outro cliente. Compare com Bruno, cujo histórico inclui **1984**.
7. Avalie uma resposta como útil ou não útil e confira a confirmação. Pergunte também pelo autor de um livro do catálogo e teste uma recusa: “Monte uma nave de chocolate e venda uma passagem para Marte”. O chat deve recusar o pedido fora do contexto e orientar para livros; não deve inventar um produto à venda.
8. Após enviar uma pergunta real pelo site, execute `ollama ps` em outro terminal. Deve aparecer `livraria-hf-v1:latest` enquanto carregado. `ollama list` comprova instalação; `ps` comprova carregamento naquele momento. Sem uso por alguns minutos, o modelo pode sair da memória e ser recarregado na próxima pergunta.

### Pagamento acadêmico

Cartões aprováveis: `4111111111111111`, `5555555555554444` e `4012888888881881`. Use a bandeira correspondente, CVV sintético `123` e validade futura aceita pelo formulário. `4000000000000002` demonstra recusa; `4000000000009995` demonstra indisponibilidade/processamento. Não há cobrança real nem integração com adquirente comercial. A soma dos cartões precisa coincidir com o saldo após os cupons.

## 9. Configurações e credenciais

| Configuração | Como é usada |
|---|---|
| `JAVA_HOME` | Pasta do JDK 25; definida em cada terminal usado. |
| `LIVRARIA_DB_URL` | JDBC do PostgreSQL. O launcher fixa o banco `ecommerce_livros_entrega_final`, host 127.0.0.1 e a porta selecionada. |
| `LIVRARIA_DB_USUARIO` / `LIVRARIA_DB_SENHA` | Usuário e senha locais do PostgreSQL; o launcher solicita a senha quando ausente. |
| `LIVRARIA_ADMIN_USUARIO` / `LIVRARIA_ADMIN_SENHA_HASH` | Configurados por `scripts/configurar-admin.ps1`; o segundo campo recebe hash, nunca senha em texto. |
| `LIVRARIA_IA_HABILITADA` / `LIVRARIA_IA_MODELO` | Launcher define `true` e `livraria-hf-v1`. |
| `livraria.ia.url` | Endpoint padrão `http://127.0.0.1:11434`; para execução direta pode ser alterado por argumento Spring `--livraria.ia.url=...`. |
| `LIVRARIA_CHAVE_CARTOES` | Criptografia AES-GCM. A carga acadêmica usa a chave de demonstração já definida no projeto; alterá-la torna os cartões desta carga ilegíveis. Não reutilizar a chave acadêmica para dados reais. |

As senhas solicitadas não são gravadas neste README. O launcher restaura as variáveis que ele próprio modificou ao encerrar. Uma variável definida manualmente pelo operador continua no processo até ser removida ou o terminal fechar. Não publique capturas de variáveis, arquivos locais de segredo ou dumps de bancos pessoais.

## 10. Testes automatizados

Para testes Java, no projeto com JDK 25:

```powershell
Set-Location -LiteralPath $projetoEntrega
.\scripts\maven-cliente.ps1 test
```

Confira o resumo do Maven e `target/surefire-reports/`; este comando não executa Cypress. Falhas devem ser analisadas, sem simplesmente registrar a compilação como teste aprovado.

Para instalar os testes de navegador:

```powershell
Set-Location -LiteralPath $projetoEntrega
node --version
npm.cmd --version
npm.cmd ci
Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
```

As suítes antigas de clientes, pedidos, pagamento, entregas, reservas e trocas usam **H2 isolado**, não a base PostgreSQL demonstrada. Em um terminal dedicado, configure o mesmo JDK e execute:

```powershell
.\scripts\iniciar-clientes.ps1 -Testes -Reservas
```

Aguarde iniciar na porta 8081. Em outro terminal, dentro do projeto, execute com navegador visível:

```powershell
Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
npm.cmd run test:e2e:completo -- --headed
```

O gráfico possui preparação própria em PostgreSQL descartável, porta 55432, aplicação 8082:

```powershell
.\scripts\testar-grafico.ps1 -Visivel
```

Esse helper recria **somente seu banco isolado de testes** em `tmp/grafico-postgres`. Não usa a base restaurada da demonstração. Não rode simultaneamente com outra execução do mesmo helper.

O executor do chatbot foi adaptado para a cópia restaurada: banco `ecommerce_livros_entrega_final`, aplicação 8086 e senha acadêmica `Entrega@2026`. Com a aplicação da seção 7 ativa, execute em outro terminal do projeto:

```powershell
.\scripts\testar-chatbot.ps1 -Visivel
```

Ele solicita a senha local do PostgreSQL. Para outro endereço/porta de teste, informe explicitamente os parâmetros, por exemplo:

```powershell
.\scripts\testar-chatbot.ps1 -Visivel -BaseUrl 'http://127.0.0.1:8086' -Banco ecommerce_livros_entrega_final -PortaBanco 55436 -UsuarioBanco livraria_teste
```

O exemplo alternativo pressupõe uma instância acadêmica já preparada nessa porta; o executor não cria o banco nem inicia a aplicação. Para a restauração comum, use o primeiro comando, com PostgreSQL 5432. As variáveis opcionais `LIVRARIA_DB_NOME`, `LIVRARIA_DB_PORTA`, `LIVRARIA_DB_USUARIO`, `LIVRARIA_DB_SERVIDOR`, `LIVRARIA_PSQL` e `LIVRARIA_CHAT_BASE_URL` permitem selecionar uma cópia específica. `LIVRARIA_CHAT_SENHA` altera apenas a senha de acesso das contas acadêmicas, sem mudar o banco; não deve receber a senha do PostgreSQL. Os e-mails Ana/Bruno e os históricos esperados continuam sendo os da massa de demonstração.

Os oito cenários usam a IA real e conferem autoria, personalização, separação dos dois históricos, busca por categoria, tema, sequência de estudo, persistência de feedback e proteção contra avaliação de mensagem de outro cliente. O primeiro também confere o banco e o modelo `livraria-hf-v1` registrado na mensagem. Os testes gravam novas conversas, ajustam as preferências de Ana/Bruno e registram uma avaliação técnica identificada como automatizada; execute na cópia acadêmica, preservando os registros anteriores. O resultado fica em `output/testes/chatbot/resultado.json`. Não há comandos SQL de exclusão/reinicialização nas tarefas dessa suíte.

Os dois executores adicionais do PPT estão incluídos e comentados no código-fonte. Com PostgreSQL 18, Java 25, Node/Cypress instalados e o modelo `livraria-hf-v1` importado no Ollama, execute na raiz do projeto:

```powershell
.\scripts\testar-video.ps1 -Suite Todos -Visivel
```

Para repetir apenas um grupo, use `-Suite Escopo` (10 cenários de IA real) ou `-Suite Roteiro` (um cenário integrado). Cada execução cria um novo cluster PostgreSQL acadêmico em `tmp/video-e2e/`, restaura a carga entregue e inicia sua própria aplicação na porta 8085; o PostgreSQL temporário usa 55437. Portas ocupadas são recusadas; é possível informar `-Porta` e `-PortaBanco`. Nenhum banco pessoal é apagado ou reutilizado. Ao terminar, o helper encerra somente os processos que iniciou. Os dados temporários e as evidências permanecem para inspeção.

O roteiro cadastra o cliente, altera endereço, adiciona três cartões, compra cinco títulos nas quantidades 4/2/1/1/1, verifica a recusa do cartão de R$ 9, paga com três cartões e cupom, entrega, troca uma unidade e usa o cupom real da troca em recompra com diferença positiva no cartão. A alternância entre cliente e administrador usa login real. O teste também retarda a resposta HTTP real da finalização para verificar que o polling de reserva não substitui a confirmação do pedido; não cria uma resposta artificial nem altera o pagamento. A correção correspondente está comentada em `src/main/resources/static/reserva-carrinho.js`. Os dez testes de escopo consultam a IA sem respostas simuladas e incluem recusa criativa e fantasia literária válida.

Resultados JSON, etapas financeiras e capturas ficam em `output/testes/video/<execução>/`. O ZIP contém apenas o resumo `validacao-executores-video.json`; não inclui o cluster nem logs brutos. O comando geral de Cypress continua cobrindo 99 cenários; gráfico (12), chatbot (8) e vídeo (10 + 1) têm executores próprios, totalizando os 130 cenários do PPT. Esses grupos devem ser mostrados com navegador visível na gravação. O sucesso dos executores do vídeo não substitui uma nova execução dos outros grupos na instalação utilizada.

## 11. Como o ajuste fino é comprovado e atualizado

RNF0044 usa ajuste fino supervisionado LoRA sobre Qwen2.5-1.5B-Instruct, executado em GPU Tesla T4 no Kaggle. O relatório registra **214 exemplos**, sendo 132 derivados do catálogo, 64 de vendas, 16 de vendas/preferências e 2 correções de feedback negativo; três épocas e oito perguntas separadas para verificação. Os hashes dos adaptadores antes e depois são diferentes. A loss de treino não representa percentual de acerto.

Mostre `relatorio-treinamento.json`, `treino-revisado.jsonl`, `dados-origem.json`, `verificacao-separada.jsonl`, `respostas-antes.json` e `respostas-depois.json`, junto do notebook. São evidências do treinamento anterior; as três avaliações da carga SQL não devem ser apresentadas como três avaliações humanas novas, nem como o conjunto completo que originou o ajuste.

As preferências são declaradas pelo próprio cliente (categorias e interesses), salvas no banco e combinadas com compras entregues. O backend fornece fatos atuais do catálogo/histórico e aplica verificações de escopo/ancoragem. Assim, uma resposta correta não prova isoladamente aprendizado dos pesos: a comprovação do ajuste está nos arquivos e hashes do treinamento.

Novos dados entram por um ciclo **manual**: registrar vendas e avaliações → administrador exportar em `/admin/chatbot/dados-treinamento` → revisar correções e separar verificação → executar o notebook de treinamento → gerar novo relatório e GGUF → validar respostas → importar e ativar a nova versão. Apenas salvar feedback ou enviar contexto ao modelo não realiza treinamento automático. GPU gratuita depende das cotas da plataforma; não é necessária para executar localmente o modelo já entregue.

## 12. Parar, reiniciar e preservar dados

No terminal do servidor, use **Ctrl+C** e aguarde encerrar. Para reiniciar, repita a seção 7; em terminal novo, repita os caminhos/Java da seção 3. Não repita a carga SQL para reiniciar. Clientes, compras, preferências e avaliações continuam no PostgreSQL após fechar o navegador ou desligar a aplicação.

Para backup adicional da base restaurada, escolha uma pasta de destino existente e use a ferramenta da mesma versão:

```powershell
$backupEntrega = Read-Host 'Caminho completo do novo arquivo de backup .dump'
& 'C:\Program Files\PostgreSQL\18\bin\pg_dump.exe' -h 127.0.0.1 -p 5432 -U postgres -W -d ecommerce_livros_entrega_final -Fc -f $backupEntrega
if ($LASTEXITCODE -ne 0) { throw 'Backup não concluído; confira o erro do pg_dump.' }
```

Escolha um nome novo para não sobrescrever outro backup. O backup custom inclui objetos grandes; sua restauração por `pg_restore` é um procedimento diferente do pacote SQL entregue e deve ocorrer em destino separado apropriado. Um backup criado após novas operações contém essa situação posterior, não a massa inicial do vídeo.

## 13. Publicação / deploy e limites da entrega

O deploy reproduzível descrito aqui é **local**: instalar as dependências, compilar o JAR, restaurar o PostgreSQL, importar o modelo, configurar credenciais e iniciar pelo launcher. Em outro computador Windows, repita as seções 1–8 e use os caminhos desse computador. IntelliJ não é obrigatório para executar o JAR.

**Não há publicação pública em nuvem comprovada.** Não são fornecidos domínio, certificado HTTPS, pipeline ou imagem Docker validada. Para hospedagem externa ainda é necessário preparar servidor compatível com Java 25/PostgreSQL/Ollama, gestão de segredos, acesso de rede, HTTPS, revisão dos controles de acesso e validação completa. O perfil de pagamento é demonstrativo. Compartilhar os artefatos por links liberados, como exige a entrega, não equivale a hospedar a aplicação. Esta pendência deve permanecer indicada no checklist do PPT.

Outras limitações conhecidas: gráfico considera somente pedidos ENTREGUE (divergência de estados prevista no DRS); exportação de planilha e limite de 1–24 meses não foram concluídos; gestão completa de livros/ativação e alguns fluxos de troca seguem parciais. Consultar DVP, casos de uso e plano de testes finais para a classificação por requisito. Este README não declara o DRS integralmente atendido.

## 14. Diagnóstico rápido

| Sintoma | Conferência / correção |
|---|---|
| `release version 25 not supported` ou versão de classe incompatível | Confirme JAVA_HOME, Java/javac 25 e o `-Java` passado ao launcher. |
| Senha de `postgres` falhou / erro de JDBC ou dialect | Confirme serviço, porta, nome do banco e senha local. Corrija a conexão; definir um dialect não corrige autenticação. |
| Porta ocupada | Identifique o terminal existente ou escolha outra `-PortaAplicacao`. Não encerre processos desconhecidos. |
| `schema-validation` falhou | Confira que a restauração concluiu no banco correto e que fonte/JAR correspondem. Não mude para `ddl-auto=update` para esconder divergência. |
| Ollama não encontrado | Reabra terminal após instalação; confirme o executável no PATH. |
| API 11434 não responde | Abra Ollama ou execute `ollama serve` em terminal separado. |
| Modelo ausente ou hash divergente | Confira GGUF/relatório/Modelfile da mesma versão e refaça a importação apenas com arquivos corretos. |
| Login de Ana/Bruno recusado | Na cópia desta entrega, use `Entrega@2026`, confira a porta 8086 e o banco selecionado; testes legados usam outra senha. |
| IA demora | Aguarde o carregamento, confira `ollama ps` e recursos do computador; evite vários processos de testes pesados simultâneos. |
| Cypress informa task não registrada | O chat PostgreSQL tem configuração específica; a configuração geral não registra suas tarefas SQL. Veja a limitação da seção 10. |

## 15. O que foi conferido nesta revisão

- Comandos e parâmetros foram confrontados com os scripts e código existentes.
- O GGUF local corresponde ao SHA-256 do relatório do ajuste fino.
- A restauração SQL foi previamente validada em instância isolada: conteúdo das 28 tabelas, objetos grandes, vínculos, sequências, total do gráfico, rollback e recusa de destino/reaplicação. Ver `banco-dados/VALIDACAO.json`.
- Na revisão dos executores em 05/12/2026, a aplicação foi iniciada na cópia PostgreSQL restaurada da porta 55436 e os **oito cenários do chatbot passaram**, com navegador visível e modelo real, em 6 minutos e 31 segundos. Consulte [relatório dessa execução](ajuste-testes-chatbot/RELATORIO_TESTES.md). Isso resolve a pendência do executor antigo; não é uma nova aprovação de todas as suítes nem uma instalação completa por outra pessoa. O relatório SQL anterior preserva seu registro histórico da etapa em que a abertura adicional ainda não havia sido executada.
- **O teste de instalação por alguém de fora do grupo, solicitado pelo professor, ainda precisa ser feito** seguindo este guia e registrando data, ambiente e problemas encontrados. Resultados históricos não substituem essa validação.
