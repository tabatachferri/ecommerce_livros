# RNF0044: importa somente um GGUF com evidências de ajuste fino e hash verificado.
param([Parameter(Mandatory=$true)][string]$Pasta,[string]$Modelo='livraria-hf-v1')
$ErrorActionPreference='Stop'
$pastaModeloChat=(Resolve-Path -LiteralPath $Pasta).Path
$ggufChat=Join-Path $pastaModeloChat 'livraria-hf-ajustado-q4_k_m.gguf'
$relatorioChat=Join-Path $pastaModeloChat 'relatorio-treinamento.json'
if(-not (Test-Path -LiteralPath $ggufChat) -or -not (Test-Path -LiteralPath $relatorioChat)){
    throw 'Extraia as evidências e coloque o GGUF na mesma pasta do relatório.'
}
$rChat=Get-Content -LiteralPath $relatorioChat -Raw | ConvertFrom-Json
if(-not $rChat.parametrosAlterados -or $rChat.hashAdaptadoresAntes -eq $rChat.hashAdaptadoresDepois){
    throw 'O relatório não comprova alteração dos adaptadores. Não importe como modelo treinado.'
}
# O nome exato do campo de hash é validado contra o relatório gerado pelo notebook.
$hashEsperadoChat=$rChat.conversao.sha256
if(-not $hashEsperadoChat){throw 'Relatório sem conversao.sha256; confira os arquivos exportados pelo notebook.'}
if((Get-FileHash -LiteralPath $ggufChat -Algorithm SHA256).Hash -ine $hashEsperadoChat){throw 'O GGUF não corresponde ao relatório.'}
Push-Location -LiteralPath $pastaModeloChat
try {
    # RNF0044: localiza também a instalação padrão quando o terminal foi aberto antes de instalar o Ollama.
    $comandoOllamaChat=Get-Command ollama.exe -ErrorAction SilentlyContinue
    $executavelOllamaChat=if($comandoOllamaChat){$comandoOllamaChat.Source}else{Join-Path $env:USERPROFILE 'AppData/Local/Programs/Ollama/ollama.exe'}
    if(-not (Test-Path -LiteralPath $executavelOllamaChat)){throw 'Ollama não encontrado. Confira a instalação local.'}
    & $executavelOllamaChat create $Modelo -f Modelfile
    if($LASTEXITCODE -ne 0){throw 'Falha na importação do modelo.'}
}
finally {Pop-Location}
Write-Output "Modelo $Modelo importado. Execute scripts/iniciar-chatbot.ps1 após encerrar a instância anterior."
