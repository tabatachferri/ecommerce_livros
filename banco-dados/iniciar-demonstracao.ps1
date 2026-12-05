param(
 [Parameter(Mandatory=$true)][string]$Projeto,
 [ValidateRange(1,65535)][int]$PortaBanco=5432,
 [ValidateRange(1,65535)][int]$PortaAplicacao=8086,
 [string]$UsuarioBanco='postgres',
 [string]$Java='java',
 [switch]$SemIA
)
$ErrorActionPreference='Stop'
$projetoEntrega=(Resolve-Path -LiteralPath $Projeto).Path
$jarEntrega=Join-Path $projetoEntrega 'target/ecommerce-livros-0.0.1-SNAPSHOT.jar'
if(-not(Test-Path -LiteralPath $jarEntrega)){throw 'Compile antes no projeto: .\scripts\maven-cliente.ps1 ''-DskipTests'' package'}
if(Get-NetTCPConnection -LocalPort $PortaAplicacao -State Listen -ErrorAction SilentlyContinue){throw "Porta $PortaAplicacao ocupada. A instância existente foi preservada; escolha outra porta."}
if(-not $SemIA){
 $modelosEntrega=Invoke-RestMethod 'http://127.0.0.1:11434/api/tags' -TimeoutSec 10
 if(-not($modelosEntrega.models | Where-Object {$_.name -in @('livraria-hf-v1','livraria-hf-v1:latest')})){
  throw 'O modelo livraria-hf-v1 não está no Ollama. Importe o modelo ajustado ou use -SemIA somente para conferir o banco.'
 }
}
$nomesEntrega=@('LIVRARIA_DB_URL','LIVRARIA_DB_USUARIO','LIVRARIA_DB_SENHA','LIVRARIA_IA_HABILITADA','LIVRARIA_IA_MODELO','LIVRARIA_ADMIN_USUARIO','LIVRARIA_ADMIN_SENHA_HASH')
$anterioresEntrega=@{}
foreach($nomeEntrega in $nomesEntrega){$anterioresEntrega[$nomeEntrega]=[Environment]::GetEnvironmentVariable($nomeEntrega,'Process')}
try {
 $env:LIVRARIA_DB_URL="jdbc:postgresql://127.0.0.1:$PortaBanco/ecommerce_livros_entrega_final"
 $env:LIVRARIA_DB_USUARIO=$UsuarioBanco
 if(-not $env:LIVRARIA_DB_SENHA){
  $segredoEntrega=Read-Host 'Senha do PostgreSQL (não aparece na tela)' -AsSecureString
  $env:LIVRARIA_DB_SENHA=[System.Net.NetworkCredential]::new('', $segredoEntrega).Password
  $segredoEntrega.Dispose()
 }
 if(-not $env:LIVRARIA_ADMIN_USUARIO -or -not $env:LIVRARIA_ADMIN_SENHA_HASH){
  & (Join-Path $projetoEntrega 'scripts/configurar-admin.ps1')
 }
 $env:LIVRARIA_IA_HABILITADA=if($SemIA){'false'}else{'true'}
 $env:LIVRARIA_IA_MODELO='livraria-hf-v1'
 Write-Host "Usando somente ecommerce_livros_entrega_final. Abra http://localhost:$PortaAplicacao/livros"
 # validate confere a estrutura restaurada; não pede ao Hibernate para criar ou atualizar tabelas.
 & $Java -jar $jarEntrega '--spring.profiles.active=postgres,demonstracao' '--spring.jpa.hibernate.ddl-auto=validate' '--spring.sql.init.mode=never' "--server.port=$PortaAplicacao"
 if($LASTEXITCODE -ne 0){throw 'A aplicação encerrou com erro. Confira a mensagem do Java.'}
} finally {
 foreach($nomeEntrega in $nomesEntrega){[Environment]::SetEnvironmentVariable($nomeEntrega,$anterioresEntrega[$nomeEntrega],'Process')}
}
