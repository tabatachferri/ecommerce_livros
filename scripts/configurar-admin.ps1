# Intervenção RF0039/RF0040: configura a conta administrativa local sem gravar a senha em arquivo ou no histórico.
param([string]$Usuario)
$ErrorActionPreference = 'Stop'
if (-not $Usuario) { $Usuario = Read-Host 'Nome do administrador' }
if ([string]::IsNullOrWhiteSpace($Usuario) -or $Usuario.Length -gt 100) {
    throw 'Informe um nome administrativo de 1 a 100 caracteres.'
}
$senhaAdminSegura = Read-Host 'Senha do administrador (mínimo de 8 caracteres)' -AsSecureString
$ponteiroAdmin = [IntPtr]::Zero
$derivadorAdmin = $null
$aleatorioAdmin = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try {
    # Intervenção: gera o mesmo PBKDF2-SHA256 de ProtecaoDados; a variável do ambiente recebe apenas o hash com salt.
    $ponteiroAdmin = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($senhaAdminSegura)
    $textoAdmin = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ponteiroAdmin)
    # Intervenção RNF0031: aplica a composição de senha já utilizada no projeto ao configurar o administrador.
    if ($textoAdmin.Length -lt 8 -or $textoAdmin.Length -gt 128 -or
        $textoAdmin -cnotmatch '\p{Lu}' -or $textoAdmin -cnotmatch '\p{Ll}' -or
        $textoAdmin -notmatch '[^\p{L}\p{N}\s]') {
        throw 'Use senha de 8 a 128 caracteres, com maiúscula, minúscula e caractere especial.'
    }
    $saltAdmin = New-Object byte[] 16
    $aleatorioAdmin.GetBytes($saltAdmin)
    $bytesAdmin = [Text.Encoding]::UTF8.GetBytes($textoAdmin)
    $derivadorAdmin = [System.Security.Cryptography.Rfc2898DeriveBytes]::new(
        $bytesAdmin, $saltAdmin, 210000, [System.Security.Cryptography.HashAlgorithmName]::SHA256)
    $hashAdmin = [Convert]::ToBase64String($derivadorAdmin.GetBytes(32))
    $env:LIVRARIA_ADMIN_USUARIO = $Usuario
    $env:LIVRARIA_ADMIN_SENHA_HASH = 'pbkdf2$210000$' + [Convert]::ToBase64String($saltAdmin) + '$' + $hashAdmin
    Write-Host 'Acesso configurado neste terminal. Inicie a aplicação aqui com ./scripts/iniciar-clientes.ps1.'
} finally {
    # Intervenção: libera os objetos e o buffer temporário; a senha não é exibida nem persistida pelo script.
    if ($ponteiroAdmin -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ponteiroAdmin) }
    if ($null -ne $bytesAdmin) { [Array]::Clear($bytesAdmin, 0, $bytesAdmin.Length) }
    $textoAdmin = $null
    $senhaAdminSegura.Dispose()
    if ($null -ne $derivadorAdmin) { $derivadorAdmin.Dispose() }
    $aleatorioAdmin.Dispose()
}
