# Intervenção RF0055: comando único prepara PostgreSQL descartável local, inicia a aplicação e testa somente o gráfico.
param([switch]$Visivel, [switch]$SomentePreparar)
$ErrorActionPreference='Stop'
$raizGrafico=Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raizGrafico
$pgGrafico=Get-ChildItem -LiteralPath 'C:/Program Files/PostgreSQL' -Directory | Sort-Object Name -Descending | Select-Object -First 1
if(-not $pgGrafico){throw 'Instale PostgreSQL antes de executar esta suíte.'}
$binGrafico=Join-Path $pgGrafico.FullName 'bin'
$env:LIVRARIA_PSQL=Join-Path $binGrafico 'psql.exe'
$pastaGrafico=Join-Path $raizGrafico 'tmp/grafico-postgres'
$dadosGrafico=Join-Path $pastaGrafico 'data'
New-Item -ItemType Directory -Path $pastaGrafico -Force | Out-Null
& (Join-Path $PSScriptRoot 'maven-cliente.ps1') '-DskipTests' package
if($LASTEXITCODE -ne 0){throw 'Falha ao compilar a aplicação.'}
if(-not (Test-Path -LiteralPath (Join-Path $dadosGrafico 'PG_VERSION'))){
 # Intervenção: cluster próprio, autenticação de teste apenas em loopback e nenhuma alteração no serviço da porta 5432.
 & (Join-Path $binGrafico 'initdb.exe') -D $dadosGrafico -U livraria_teste --auth-local=trust --auth-host=trust --encoding=UTF8 --locale=C
 if($LASTEXITCODE -ne 0){throw 'Falha ao preparar PostgreSQL isolado.'}
}
$appGrafico=$null
try{
 & (Join-Path $binGrafico 'pg_ctl.exe') -D $dadosGrafico status 2>$null
 if($LASTEXITCODE -ne 0){
  # Intervenção Windows: pg_ctl inicia o servidor destacado, sem prender a captura de saída do PowerShell.
  $iniciadorPgGrafico=Start-Process -FilePath (Join-Path $binGrafico 'pg_ctl.exe') -ArgumentList @('-D',$dadosGrafico,'-l',(Join-Path $pastaGrafico 'postgres.log'),'-o','"-p 55432 -h 127.0.0.1"','-w','start') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $pastaGrafico 'pgctl.log') -RedirectStandardError (Join-Path $pastaGrafico 'pgctl.err')
  $iniciadorPgGrafico.WaitForExit()
  # Intervenção Windows PowerShell 5.1: confirma o servidor por status; ExitCode de Start-Process pode retornar nulo.
  & (Join-Path $binGrafico 'pg_ctl.exe') -D $dadosGrafico status *> $null
  if($LASTEXITCODE -ne 0){throw 'Não foi possível iniciar o PostgreSQL de testes na porta 55432.'}
 }
 # Intervenção: recria somente o banco de teste do cluster acima, com nome e endereço fixos; nunca usa ecommerce_livros.
 & (Join-Path $binGrafico 'dropdb.exe') -h 127.0.0.1 -p 55432 -U livraria_teste --if-exists --force livraria_grafico_e2e
 if($LASTEXITCODE -ne 0){throw 'Falha ao preparar banco isolado.'}
 & (Join-Path $binGrafico 'createdb.exe') -h 127.0.0.1 -p 55432 -U livraria_teste livraria_grafico_e2e
 if($LASTEXITCODE -ne 0){throw 'Falha ao criar banco isolado.'}
 $env:LIVRARIA_GRAFICO_DB_URL='jdbc:postgresql://127.0.0.1:55432/livraria_grafico_e2e'
 $env:LIVRARIA_GRAFICO_DB_USUARIO='livraria_teste'
 $env:LIVRARIA_GRAFICO_DB_SENHA=''
 $javaGrafico=if($env:JAVA_HOME){Join-Path $env:JAVA_HOME 'bin/java.exe'}else{'java.exe'}
 $temporarioGrafico=Join-Path $raizGrafico 'tmp/jvm';New-Item -ItemType Directory -Path $temporarioGrafico -Force | Out-Null
 # Intervenção RNF0011: usa a mesma JVM otimizada do spring-boot:run (Maven), reduzindo compilação concorrente no primeiro acesso.
 $appGrafico=Start-Process -FilePath $javaGrafico -WorkingDirectory $raizGrafico -ArgumentList @('-XX:TieredStopAtLevel=1',"-Djava.io.tmpdir=$temporarioGrafico","-Djdk.net.unixdomain.tmpdir=$temporarioGrafico",'-jar','target/ecommerce-livros-0.0.1-SNAPSHOT.jar','--spring.profiles.active=e2e,postgres,grafico-e2e') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $pastaGrafico 'app.log') -RedirectStandardError (Join-Path $pastaGrafico 'app.err')
 $prontoGrafico=$false
 for($tentativaGrafico=0;$tentativaGrafico -lt 90;$tentativaGrafico++){
  if($appGrafico.HasExited){throw "Aplicação parou. Consulte $pastaGrafico/app.log"}
  # Intervenção: aguarda a transação de carga histórica terminar antes de aceitar testes de interface.
  # Intervenção Windows PowerShell 5.1: tabelas ainda ausentes são esperadas durante a inicialização;
  # evita que o stderr transitório do psql interrompa a espera antes de a aplicação ficar pronta.
  $preferenciaErrosGrafico=$ErrorActionPreference
  try {
   $ErrorActionPreference='Continue'
   $quantidadeGrafico=& $env:LIVRARIA_PSQL -h 127.0.0.1 -p 55432 -U livraria_teste -d livraria_grafico_e2e -At -c 'SELECT count(*) FROM pedido_compra' 2>$null
   $consultaProntaGrafico=$LASTEXITCODE -eq 0
  } finally {$ErrorActionPreference=$preferenciaErrosGrafico}
  if($consultaProntaGrafico -and $quantidadeGrafico -eq '12'){
   try{$respostaGrafico=Invoke-WebRequest 'http://localhost:8082/admin/acesso' -UseBasicParsing -TimeoutSec 2;if($respostaGrafico.StatusCode -eq 200){$prontoGrafico=$true;break}}catch{}
  }
  Start-Sleep -Seconds 1
 }
 if(-not $prontoGrafico){throw 'A aplicação de teste não ficou pronta. Consulte app.log.'}
 if($SomentePreparar){Write-Output 'Preparado em http://localhost:8082. Use admin.hf / Entrega@2026. Pressione Enter para encerrar.';Read-Host | Out-Null}
 else{
  # Intervenção: variáveis de execução do Electron do editor não devem interferir no Cypress.
  Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
  if($Visivel){& npm.cmd run test:e2e:grafico -- --headed}else{& npm.cmd run test:e2e:grafico}
  if($LASTEXITCODE -ne 0){throw 'Há falhas na suíte do gráfico. Consulte output/testes/grafico/resultado.json.'}
 }
}finally{
 # Intervenção: encerra somente os processos criados para esta demonstração; o PostgreSQL pessoal continua ativo.
 if($appGrafico -and -not $appGrafico.HasExited){Stop-Process -Id $appGrafico.Id -ErrorAction SilentlyContinue}
 & (Join-Path $binGrafico 'pg_ctl.exe') -D $dadosGrafico -m fast -w stop 2>$null
}
