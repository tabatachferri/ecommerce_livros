# RNF0044: o modelo ajustado precisa existir; não substitui silenciosamente pelo modelo-base.
param([string]$Modelo='livraria-hf-v1')
$ErrorActionPreference='Stop'
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
$modelosChat=Invoke-RestMethod 'http://127.0.0.1:11434/api/tags' -TimeoutSec 10
if(-not ($modelosChat.models | Where-Object {$_.name -eq $Modelo -or $_.name -eq ($Modelo+':latest')})){
    throw "Modelo $Modelo não instalado. Importe o GGUF ajustado antes da apresentação."
}
$env:LIVRARIA_IA_HABILITADA='true'
$env:LIVRARIA_IA_MODELO=$Modelo
& (Join-Path $PSScriptRoot 'iniciar-grafico.ps1') -Demonstracao
