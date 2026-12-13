param([string]$Key)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot

if (-not $Key) {
    $secure = Read-Host "Chave do jogador" -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try {
        $Key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}

$Key = $Key.Trim()
$Key = $Key -replace "^[Bb]earer\s*", ""
if (-not $Key) {
    Write-Error "chave vazia"
    exit 1
}
if ($Key -match "[`r`n]") {
    Write-Error "chave invalida: quebra de linha"
    exit 1
}

$path = Join-Path $Root ".env"
$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText($path, "DMRPG_KEY=$Key`n", $utf8)
Write-Host "chave salva em $path"
