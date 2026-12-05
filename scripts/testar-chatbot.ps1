# RNF0044: executa a interface e confere a persistência no mesmo banco da entrega.
param(
 [switch]$Abrir,[switch]$Visivel,
 [ValidateSet('chrome','electron')][string]$Navegador='electron',
 [string]$BaseUrl=$(if($env:LIVRARIA_CHAT_BASE_URL){$env:LIVRARIA_CHAT_BASE_URL}else{'http://localhost:8086'}),
 [string]$Banco=$(if($env:LIVRARIA_DB_NOME){$env:LIVRARIA_DB_NOME}else{'ecommerce_livros_entrega_final'}),
 [ValidateRange(1,65535)][int]$PortaBanco=$(if($env:LIVRARIA_DB_PORTA){[int]$env:LIVRARIA_DB_PORTA}else{5432}),
 [string]$UsuarioBanco=$(if($env:LIVRARIA_DB_USUARIO){$env:LIVRARIA_DB_USUARIO}else{'postgres'})
)
$ErrorActionPreference='Stop'
if($Banco -notmatch '^[a-zA-Z_][a-zA-Z0-9_]*$'){throw 'Nome de banco inválido.'}
$uriChat=[uri]$BaseUrl
if(-not $uriChat.IsAbsoluteUri -or $uriChat.Scheme -notin @('http','https')){throw 'BaseUrl deve ser uma URL HTTP válida.'}
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
$nomesChat=@('LIVRARIA_CHAT_BASE_URL','LIVRARIA_DB_NOME','LIVRARIA_DB_PORTA','LIVRARIA_DB_USUARIO','LIVRARIA_DB_SENHA','ELECTRON_RUN_AS_NODE')
$anterioresChat=@{}
foreach($nomeChat in $nomesChat){$anterioresChat[$nomeChat]=[Environment]::GetEnvironmentVariable($nomeChat,'Process')}
try {
 $env:LIVRARIA_CHAT_BASE_URL=$BaseUrl.TrimEnd('/')
 $env:LIVRARIA_DB_NOME=$Banco
 $env:LIVRARIA_DB_PORTA=[string]$PortaBanco
 $env:LIVRARIA_DB_USUARIO=$UsuarioBanco
 # Entrega final: testa a URL selecionada, em vez de exigir a instância antiga da porta 8080.
 try {Invoke-WebRequest ($env:LIVRARIA_CHAT_BASE_URL+'/chatbot/acesso') -UseBasicParsing -TimeoutSec 15 | Out-Null}
 catch {throw 'A aplicação selecionada não respondeu. Inicie-a com PostgreSQL e o modelo ajustado antes dos testes.'}
 if(-not(Test-Path Env:LIVRARIA_DB_SENHA)){
  $senhaChat=Read-Host 'Senha do PostgreSQL (não é a senha do cliente)' -AsSecureString
  try {$env:LIVRARIA_DB_SENHA=[Net.NetworkCredential]::new('',$senhaChat).Password}
  finally {$senhaChat.Dispose()}
 }
 Write-Host "Chatbot: $env:LIVRARIA_CHAT_BASE_URL | banco: $Banco | porta PostgreSQL: $PortaBanco"
 # A senha não é impressa. Remove a opção herdada que impede iniciar o navegador e restaura ao sair.
 Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
 if($Abrir){& npx.cmd cypress open --config-file cypress.chatbot.config.js}
 else {
  $argumentosChat=@('cypress','run','--browser',$Navegador,'--config-file','cypress.chatbot.config.js')
  if($Visivel){$argumentosChat+='--headed'}
  & npx.cmd @argumentosChat
 }
 if($LASTEXITCODE -ne 0){throw 'Há falhas no chatbot. Consulte output/testes/chatbot/resultado.json.'}
} finally {
 # Não deixa credenciais capturadas pelo executor no terminal depois do teste.
 foreach($nomeChat in $nomesChat){[Environment]::SetEnvironmentVariable($nomeChat,$anterioresChat[$nomeChat],'Process')}
}
