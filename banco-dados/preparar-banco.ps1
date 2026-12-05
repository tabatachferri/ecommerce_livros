param(
 [ValidateSet('127.0.0.1','localhost')][string]$Servidor='127.0.0.1',
 [ValidateRange(1,65535)][int]$Porta=5432,
 [string]$Usuario='postgres',
 [string]$PastaPostgreSQL=(Join-Path $env:ProgramFiles 'PostgreSQL/18/bin'),
 [switch]$SomenteConferir
)
$ErrorActionPreference='Stop'
# O destino é fixo. O banco ecommerce_livros não recebe nenhuma escrita destes scripts.
$bancoEntrega='ecommerce_livros_entrega_final'
$psqlEntrega=Join-Path $PastaPostgreSQL 'psql.exe'
if(-not(Test-Path -LiteralPath $psqlEntrega)){throw 'psql.exe não encontrado. Informe -PastaPostgreSQL com a pasta bin do PostgreSQL 18.'}
$senhaTemporariaEntrega=$false
try {
 if(-not $env:PGPASSWORD){
  $senhaSeguraEntrega=Read-Host "Senha de $Usuario no PostgreSQL (não aparece na tela)" -AsSecureString
  $ponteiroEntrega=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($senhaSeguraEntrega)
  try{$env:PGPASSWORD=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($ponteiroEntrega);$senhaTemporariaEntrega=$true}
  finally{[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ponteiroEntrega)}
 }
 $conexaoEntrega=@('-X','-w','--quiet','-v','ON_ERROR_STOP=1','-h',$Servidor,'-p',"$Porta",'-U',$Usuario)
 if(-not $SomenteConferir){
  Write-Host "Preparando somente o banco separado $bancoEntrega..."
  & $psqlEntrega @conexaoEntrega -d postgres -f (Join-Path $PSScriptRoot '00_criar_banco.sql')
  if($LASTEXITCODE -ne 0){throw 'Falha ao criar/conferir o banco separado.'}
  & $psqlEntrega @conexaoEntrega -d $bancoEntrega -f (Join-Path $PSScriptRoot 'restaurar.sql')
  if($LASTEXITCODE -ne 0){throw 'Restauração interrompida. A transação foi desfeita; confira a mensagem anterior. Uma base já carregada não é sobrescrita.'}
 } else {
  & $psqlEntrega @conexaoEntrega -d $bancoEntrega -f (Join-Path $PSScriptRoot '04_conferir.sql')
  if($LASTEXITCODE -ne 0){throw 'Conferência identificou uma divergência.'}
 }
 Write-Host "Concluído: $bancoEntrega. O banco anterior foi preservado."
} finally {
 if($senhaTemporariaEntrega){Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue}
}
