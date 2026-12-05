# Intervenção RF0055: inicia o gráfico no PostgreSQL persistente com credenciais fornecidas localmente.
param([switch]$Demonstracao)
$ErrorActionPreference='Stop'
$raizHistorico=Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raizHistorico
# Intervenção: orienta o reinício sem encerrar automaticamente uma instância já usada pelo aluno.
if(Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue){throw 'A porta 8080 já está em uso. Encerre a aplicação anterior com Ctrl+C no terminal dela antes de iniciar o gráfico.'}
$temporarioHistorico=Join-Path $raizHistorico 'tmp/jvm'
New-Item -ItemType Directory -Path $temporarioHistorico -Force | Out-Null
# Intervenção Windows/Java 25: evita caminhos longos nos sockets internos da JVM.
$env:JAVA_TOOL_OPTIONS="-Djava.io.tmpdir=$temporarioHistorico -Djdk.net.unixdomain.tmpdir=$temporarioHistorico"
if(-not $env:LIVRARIA_DB_SENHA){
    $senhaHistorico=Read-Host 'Senha do PostgreSQL' -AsSecureString
    $env:LIVRARIA_DB_SENHA=[System.Net.NetworkCredential]::new('', $senhaHistorico).Password
}
if(-not $env:LIVRARIA_ADMIN_USUARIO){$env:LIVRARIA_ADMIN_USUARIO=Read-Host 'Nome do administrador da livraria'}
if(-not $env:LIVRARIA_ADMIN_SENHA_HASH){
    # Intervenção: PBKDF2 idêntico a ProtecaoDados.hash; a senha administrativa não é gravada no projeto.
    $segredoHistorico=Read-Host 'Senha do administrador da livraria' -AsSecureString
    $textoHistorico=[System.Net.NetworkCredential]::new('', $segredoHistorico).Password
    if($textoHistorico.Length -lt 8){throw 'Use pelo menos oito caracteres para a conta administrativa.'}
    $salHistorico=New-Object byte[] 16
    $aleatorioHistorico=[Security.Cryptography.RandomNumberGenerator]::Create()
    $aleatorioHistorico.GetBytes($salHistorico);$aleatorioHistorico.Dispose()
    $derivadorHistorico=[Security.Cryptography.Rfc2898DeriveBytes]::new($textoHistorico,$salHistorico,210000,[Security.Cryptography.HashAlgorithmName]::SHA256)
    $env:LIVRARIA_ADMIN_SENHA_HASH='pbkdf2$210000$'+[Convert]::ToBase64String($salHistorico)+'$'+[Convert]::ToBase64String($derivadorHistorico.GetBytes(32))
    $derivadorHistorico.Dispose();Remove-Variable textoHistorico
}
if(-not $env:LIVRARIA_ADMIN_USUARIO){throw 'Informe um nome de administrador.'}
# Intervenção: a opção explícita usa a operadora já simulada no projeto, sem carregar a massa e2e no banco pessoal.
$perfilHistorico=if($Demonstracao){'postgres,demonstracao'}else{'postgres'}
& (Join-Path $PSScriptRoot 'maven-cliente.ps1') 'spring-boot:run' "-Dspring-boot.run.profiles=$perfilHistorico"
