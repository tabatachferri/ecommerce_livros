# Intervenção: servidor de apresentação normal preserva clientes; -Testes usa banco em memória na porta 8081.
param([switch]$Testes, [switch]$Reservas)
$ErrorActionPreference = 'Stop'
# Intervenção: o relógio controlável só pode ser iniciado explicitamente junto ao banco isolado de testes.
if ($Reservas -and -not $Testes) { throw 'Use -Reservas somente em conjunto com -Testes.' }
$raizCliente = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raizCliente
& (Join-Path $PSScriptRoot 'maven-cliente.ps1') '-DskipTests' package
if ($LASTEXITCODE -ne 0) { throw 'Não foi possível compilar o projeto.' }
$javaCliente = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin/java.exe' } else { 'java.exe' }
# Intervenção: caminho temporário curto evita falha de sockets internos do Java no Windows.
$temporarioCliente = Join-Path $raizCliente 'tmp/jvm'
New-Item -ItemType Directory -Path $temporarioCliente -Force | Out-Null
# Intervenção: desativa diagnóstico detalhado do framework na execução da apresentação.
$argumentosCliente = @("-Djava.io.tmpdir=$temporarioCliente", "-Djdk.net.unixdomain.tmpdir=$temporarioCliente", '-jar', 'target/ecommerce-livros-0.0.1-SNAPSHOT.jar', '--debug=false')
if ($Reservas) { $argumentosCliente += '--spring.profiles.active=e2e,reservas-e2e' }
elseif ($Testes) { $argumentosCliente += '--spring.profiles.active=e2e' }
& $javaCliente @argumentosCliente
