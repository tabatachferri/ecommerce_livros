# Intervenção: seleciona Java 25 e Maven instalado/cacheado, inclusive quando o wrapper não inicia.
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$MavenArgs)
$ErrorActionPreference = 'Stop'
$raizCliente = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raizCliente
if (-not $env:JAVA_HOME) {
    $jdkCliente = Get-ChildItem -LiteralPath 'C:/Program Files/Java' -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like 'jdk-25*' } | Select-Object -First 1
    if ($jdkCliente) { $env:JAVA_HOME = $jdkCliente.FullName }
}
$perfilCliente = [Environment]::GetFolderPath('UserProfile')
if (-not $perfilCliente -or -not (Test-Path -LiteralPath (Join-Path $perfilCliente '.m2'))) { $perfilCliente = $env:USERPROFILE }
# Intervenção: alguns terminais isolados informam C:\ como perfil; procura o cache nos pais do projeto.
if (-not $perfilCliente -or -not (Test-Path -LiteralPath (Join-Path $perfilCliente '.m2'))) {
    $ancestralCliente = $raizCliente
    while ($ancestralCliente) {
        if (Test-Path -LiteralPath (Join-Path $ancestralCliente '.m2')) { $perfilCliente = $ancestralCliente; break }
        $ancestralCliente = Split-Path -Parent $ancestralCliente
    }
}
$repoCliente = Join-Path $perfilCliente '.m2/repository'
$mavenInstalado = Get-Command mvn.cmd -ErrorAction SilentlyContinue
if ($mavenInstalado) { $executavelCliente = $mavenInstalado.Source }
else {
    $mavenCache = Get-ChildItem -LiteralPath (Join-Path $perfilCliente '.m2/wrapper/dists') -Recurse -Filter mvn.cmd -ErrorAction SilentlyContinue | Select-Object -First 1
    $executavelCliente = if ($mavenCache) { $mavenCache.FullName } else { Join-Path $raizCliente 'mvnw.cmd' }
}
# Intervenção: informa o repositório explicitamente para evitar usar C:\.m2 por engano.
& $executavelCliente "-Dmaven.repo.local=$repoCliente" -B @MavenArgs
exit $LASTEXITCODE
