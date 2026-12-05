# Ensaio da entrega: banco novo por execução; não altera PostgreSQL pessoal nem serviços já abertos.
param([ValidateSet('Todos','Escopo','Roteiro')][string]$Suite='Todos',[switch]$Visivel,
 [ValidateRange(1024,65535)][int]$Porta=8085,[ValidateRange(49152,65535)][int]$PortaBanco=55437,
 [string]$PastaPostgreSQL='C:\Program Files\PostgreSQL\18\bin')
$ErrorActionPreference='Stop'
$raiz=Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raiz
foreach($p in @($Porta,$PortaBanco)){if(Get-NetTCPConnection -State Listen -LocalPort $p -ErrorAction SilentlyContinue){throw "Porta $p ocupada. Escolha outra; nenhuma instância existente será encerrada."}}
$marca=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$execucao=Join-Path $raiz "tmp\video-e2e\$marca"
$dados=Join-Path $execucao 'postgres'
$saida=Join-Path $raiz "output\testes\video\$marca"
New-Item -ItemType Directory -Force -Path $execucao,$saida | Out-Null
$nomes=@('PGPASSWORD','SPRING_PROFILES_ACTIVE','SPRING_DATASOURCE_URL','SPRING_DATASOURCE_USERNAME','SPRING_DATASOURCE_PASSWORD','SPRING_JPA_HIBERNATE_DDL_AUTO','SPRING_SQL_INIT_MODE','SERVER_PORT','LIVRARIA_ADMIN_USUARIO','LIVRARIA_ADMIN_SENHA_HASH','LIVRARIA_IA_HABILITADA','LIVRARIA_IA_MODELO','LIVRARIA_IA_URL','LIVRARIA_CHAVE_CARTOES','LIVRARIA_VIDEO_ISOLADO','LIVRARIA_VIDEO_URL','LIVRARIA_VIDEO_SAIDA','ELECTRON_RUN_AS_NODE')
$antes=@{};foreach($n in $nomes){$antes[$n]=[Environment]::GetEnvironmentVariable($n,'Process')}
$app=$null;$bancoIniciado=$false
try {
 if($Suite -ne 'Roteiro'){
  # Falha antes de restaurar/buildar se o modelo treinado não foi importado no Ollama local.
  $modelos=Invoke-RestMethod 'http://127.0.0.1:11434/api/tags' -TimeoutSec 10
  if(-not($modelos.models | Where-Object {$_.name -eq 'livraria-hf-v1:latest'})){throw 'Importe o modelo livraria-hf-v1 no Ollama antes de executar Escopo/Todos.'}
 }
 # Trust somente em loopback e em cluster temporário de teste, sem credenciais pessoais.
 & "$PastaPostgreSQL\initdb.exe" -D $dados -U livraria_teste --auth-local=trust --auth-host=trust --encoding=UTF8 --locale=C *> (Join-Path $saida 'initdb.log')
 if($LASTEXITCODE){throw 'initdb falhou.'}
 # Desanexa o servidor no Windows; evita prender o pipe do PowerShell.
 $pg=Start-Process "$PastaPostgreSQL\pg_ctl.exe" -ArgumentList @('-D',('"'+$dados+'"'),'-l',('"'+(Join-Path $saida 'postgres.log')+'"'),'-o',('"-h 127.0.0.1 -p '+$PortaBanco+'"'),'-w','start') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $saida 'pgctl.log') -RedirectStandardError (Join-Path $saida 'pgctl-erro.log')
 $pg.WaitForExit()
 & "$PastaPostgreSQL\pg_ctl.exe" -D $dados status *> $null
 if($LASTEXITCODE){throw 'PostgreSQL isolado não iniciou.'};$bancoIniciado=$true
 $env:PGPASSWORD='academico-isolado'
 & "$raiz\banco-dados\preparar-banco.ps1" -Servidor 127.0.0.1 -Porta $PortaBanco -Usuario livraria_teste -PastaPostgreSQL $PastaPostgreSQL *> (Join-Path $saida 'restauracao.log')
 & "$PSScriptRoot\maven-cliente.ps1" '-DskipTests' package *> (Join-Path $saida 'compilacao.log')
 if($LASTEXITCODE){throw 'Compilação falhou.'}
 $env:SPRING_PROFILES_ACTIVE='postgres,demonstracao';$env:SPRING_DATASOURCE_URL="jdbc:postgresql://127.0.0.1:$PortaBanco/ecommerce_livros_entrega_final"
 $env:SPRING_DATASOURCE_USERNAME='livraria_teste';$env:SPRING_DATASOURCE_PASSWORD='academico-isolado'
 $env:SPRING_JPA_HIBERNATE_DDL_AUTO='validate';$env:SPRING_SQL_INIT_MODE='never';$env:SERVER_PORT=[string]$Porta
 $env:LIVRARIA_ADMIN_USUARIO='admin.hf'
 $env:LIVRARIA_ADMIN_SENHA_HASH='pbkdf2$210000$ZW50cmVnYS1lMmUtMjAyNg==$5SQNYuErPHWXgOh52Jn0AXaA+W8q0AT+TiZGqdZiryg='
 $env:LIVRARIA_IA_HABILITADA='true';$env:LIVRARIA_IA_MODELO='livraria-hf-v1';$env:LIVRARIA_IA_URL='http://127.0.0.1:11434'
 Remove-Item Env:LIVRARIA_CHAVE_CARTOES -ErrorAction SilentlyContinue
 Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
 $java=if($env:JAVA_HOME){Join-Path $env:JAVA_HOME 'bin\java.exe'}else{(Get-Command java.exe).Source}
 $app=Start-Process $java -ArgumentList @('-Xmx384m','-XX:TieredStopAtLevel=1','-jar','target/ecommerce-livros-0.0.1-SNAPSHOT.jar') -WorkingDirectory $raiz -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $saida 'aplicacao.log') -RedirectStandardError (Join-Path $saida 'aplicacao-erro.log')
 $pronto=$false
 for($i=0;$i -lt 90;$i++){try{Invoke-WebRequest "http://localhost:$Porta/livros" -UseBasicParsing -TimeoutSec 2 | Out-Null;$pronto=$true;break}catch{if($app.HasExited){throw 'Aplicação encerrou. Consulte os logs.'};Start-Sleep -Seconds 1}}
 if(-not $pronto){throw 'Aplicação não respondeu.'}
 $env:LIVRARIA_VIDEO_ISOLADO='confirmado';$env:LIVRARIA_VIDEO_URL="http://localhost:$Porta";$env:LIVRARIA_VIDEO_SAIDA=$saida
 $suites=if($Suite -eq 'Todos'){@('escopo','roteiro')}else{@($Suite.ToLowerInvariant())}
 foreach($nome in $suites){
  $argsCypress=@('cypress','run','--browser','electron','--config-file',"$nome-video.config.cjs")
  if($Visivel){$argsCypress+='--headed'}
  & npx.cmd @argsCypress
  if($LASTEXITCODE){throw "Falha em $nome. Evidências: $saida"}
 }
 # Evidência somente de leitura: versão de modelo e pedidos resultantes ficam no mesmo relatório da execução.
 $sqlVideo="SELECT json_build_object('banco',current_database(),'modelos',(SELECT json_agg(m) FROM (SELECT DISTINCT modelo FROM mensagem_chat) m),'pedidos',(SELECT count(*) FROM pedido_compra),'clientes',(SELECT count(*) FROM cliente))"
 & "$PastaPostgreSQL\psql.exe" -X -w -h 127.0.0.1 -p $PortaBanco -U livraria_teste -d ecommerce_livros_entrega_final -At -c $sqlVideo | Set-Content (Join-Path $saida 'banco-apos.json') -Encoding utf8
 if($LASTEXITCODE){throw 'Falha na conferência final do banco.'}
 Write-Host "Executores aprovados. Evidências: $saida"
} finally {
 # Encerra somente os processos criados por esta execução; mantém dados e evidências para inspeção.
 if($app -and -not $app.HasExited){Stop-Process -Id $app.Id -ErrorAction SilentlyContinue}
 if($bancoIniciado){& "$PastaPostgreSQL\pg_ctl.exe" -D $dados -m fast -w stop | Out-Null}
 foreach($n in $nomes){[Environment]::SetEnvironmentVariable($n,$antes[$n],'Process')}
}
