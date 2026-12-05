# Intervenção RF0055: prepara a demonstração no PostgreSQL persistente, com cópia de segurança e sem apagar dados.
$ErrorActionPreference='Stop'
$raizCargaVendas=Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raizCargaVendas
$urlCargaVendas=if($env:LIVRARIA_DB_URL){$env:LIVRARIA_DB_URL}else{'jdbc:postgresql://localhost:5432/ecommerce_livros'}
if($urlCargaVendas -notmatch '^jdbc:postgresql://(localhost|127\.0\.0\.1):([0-9]+)/ecommerce_livros$'){throw 'A carga aceita somente o banco local ecommerce_livros.'}
$hostCargaVendas=$Matches[1]; $portaCargaVendas=$Matches[2]
$usuarioCargaVendas=if($env:LIVRARIA_DB_USUARIO){$env:LIVRARIA_DB_USUARIO}else{'postgres'}
if(-not $env:LIVRARIA_DB_SENHA){
    # Intervenção: a senha é digitada localmente e nunca gravada no código ou exibida na saída.
    $segredoCargaVendas=Read-Host 'Senha do PostgreSQL' -AsSecureString
    $env:LIVRARIA_DB_SENHA=[System.Net.NetworkCredential]::new('', $segredoCargaVendas).Password
}
$pgCargaVendas=Get-ChildItem -LiteralPath 'C:/Program Files/PostgreSQL' -Directory | Sort-Object Name -Descending | Select-Object -First 1
if(-not $pgCargaVendas){throw 'PostgreSQL não encontrado.'}
& (Join-Path $PSScriptRoot 'maven-cliente.ps1') '-DskipTests' package
if($LASTEXITCODE -ne 0){throw 'A compilação falhou; nenhum dado de demonstração foi gravado.'}
$pastaCargaVendas=Join-Path $raizCargaVendas 'tmp/carga-vendas'
New-Item -ItemType Directory -Path $pastaCargaVendas -Force | Out-Null
$backupCargaVendas=Join-Path $pastaCargaVendas ('ecommerce_livros_porta_'+$portaCargaVendas+'_antes_'+(Get-Date -Format 'yyyyMMdd_HHmmss')+'.dump')
$senhaPgAnteriorCargaVendas=$env:PGPASSWORD
try {
    # Intervenção: exportação somente de leitura antes da carga; falha no backup impede qualquer inclusão.
    $env:PGPASSWORD=$env:LIVRARIA_DB_SENHA
    & (Join-Path $pgCargaVendas.FullName 'bin/pg_dump.exe') -w -h $hostCargaVendas -p $portaCargaVendas -U $usuarioCargaVendas -d ecommerce_livros -Fc -f $backupCargaVendas
    if($LASTEXITCODE -ne 0){throw 'Falha no backup; a carga não foi executada.'}
} finally {$env:PGPASSWORD=$senhaPgAnteriorCargaVendas}
$javaCargaVendas=if($env:JAVA_HOME){Join-Path $env:JAVA_HOME 'bin/java.exe'}else{'java.exe'}
$tempCargaVendas=Join-Path $raizCargaVendas 'tmp/jvm'
New-Item -ItemType Directory -Path $tempCargaVendas -Force | Out-Null
# Intervenção: execução explícita sem servidor web; o contexto fecha depois da transação e não repete a carga no uso comum.
& $javaCargaVendas "-Djava.io.tmpdir=$tempCargaVendas" "-Djdk.net.unixdomain.tmpdir=$tempCargaVendas" -jar target/ecommerce-livros-0.0.1-SNAPSHOT.jar '--spring.profiles.active=postgres,demonstracao,carga-grafico' '--spring.main.web-application-type=none' '--livraria.carga-grafico.confirmada=true'
if($LASTEXITCODE -ne 0){throw 'A carga falhou. Confira a mensagem anterior; a transação da carga é atômica.'}
# Intervenção: confere o banco efetivamente utilizado e salva somente contagens e totais, sem dados pessoais ou senhas.
$pastaResultadoCargaVendas=Join-Path $raizCargaVendas 'output'
New-Item -ItemType Directory -Path $pastaResultadoCargaVendas -Force | Out-Null
$sqlResultadoCargaVendas=@'
SELECT json_build_object(
 'banco',current_database(),'porta',inet_server_port(),
 'clientes',(SELECT count(*) FROM cliente), 'livros',(SELECT count(*) FROM livro),
 'entradas_estoque',(SELECT count(*) FROM entrada_estoque), 'pedidos',(SELECT count(*) FROM pedido_compra),
 'pedidos_entregues',(SELECT count(*) FROM pedido_compra WHERE status='ENTREGUE'),
 'produtos_entregues',(SELECT coalesce(sum(i.quantidade*i.preco_unitario),0) FROM pedido_compra p JOIN item_pedido i ON i.pedido_id=p.id WHERE p.status='ENTREGUE'),
 'carga_aplicada',EXISTS(SELECT 1 FROM log_operacao WHERE operacao='CARGA_VENDAS_GRAFICO_V1' AND usuario='demonstracao-grafico-postgres/v1'));
'@
try {
    $env:PGPASSWORD=$env:LIVRARIA_DB_SENHA
    $resultadoCargaVendas=& (Join-Path $pgCargaVendas.FullName 'bin/psql.exe') -X -w -h $hostCargaVendas -p $portaCargaVendas -U $usuarioCargaVendas -d ecommerce_livros -At -c $sqlResultadoCargaVendas
    if($LASTEXITCODE -ne 0){throw 'A carga terminou, mas a conferência final não pôde ser consultada.'}
    $resultadoCargaVendas | Set-Content -LiteralPath (Join-Path $pastaResultadoCargaVendas 'demonstracao-vendas-postgres.json') -Encoding utf8
    Write-Output $resultadoCargaVendas
} finally {$env:PGPASSWORD=$senhaPgAnteriorCargaVendas}
Write-Output "Concluído. Backup anterior à carga: $backupCargaVendas"
