param([switch]$Local, [string]$Url)

# Configura a mesa: confere o servidor, aponta o cliente para ele, cria a chave
# quando falta e deixa o jogador pronto para a primeira cena.
#
# Uso:
#   .\scripts\start.ps1                    servidor oficial
#   .\scripts\start.ps1 -Local             servidor local em http://127.0.0.1:8787/rpc
#   .\scripts\start.ps1 -Local HOST        outro servidor, com ou sem esquema e /rpc

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Official = if ($env:DMRPG_OFFICIAL_URL) { $env:DMRPG_OFFICIAL_URL } else { "https://dmrpg.dipiapps.tec/rpc" }
$LocalDefault = if ($env:DMRPG_LOCAL_URL) { $env:DMRPG_LOCAL_URL } else { "http://127.0.0.1:8787/rpc" }
$OfficialMessage = "Servidor indisponível. Use '/start-local' para configurar uma sessão local"

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
} catch {
    # PowerShell 7 ja negocia TLS sozinho.
}

function Normalize-Url([string]$Value) {
    if ($Value -notmatch "://") {
        $Value = "http://$Value"
    }
    $Value = $Value.TrimEnd("/")
    if (-not $Value.EndsWith("/rpc")) {
        $Value = "$Value/rpc"
    }
    return $Value
}

$URL = if ($Local) { Normalize-Url ($(if ($Url) { $Url } else { $LocalDefault })) } else { Normalize-Url $Official }
$Base = $URL.Substring(0, $URL.Length - 4)

# Sem servidor não há mesa: a configuração fica como estava.
try {
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 6 -Uri "$Base/health" | Out-Null
} catch {
    if ($Local) {
        Write-Host "Servidor local indisponível em $Base."
        Write-Host "Suba a sua cópia do servidor (docs/operation/instalacao.md) e rode /start-local de novo."
        Write-Host "Se o servidor está em outra máquina, passe o endereço: /start-local 192.168.0.10:8787"
        exit 3
    }
    Write-Host $OfficialMessage
    exit 3
}

# Aponta o cliente para o servidor escolhido. Só a URL do MCP é trocada; o resto
# da configuração fica como está.
foreach ($relative in @("opencode.json", ".mcp.json", ".cursor/mcp.json", ".gemini/settings.json")) {
    $file = Join-Path $Root $relative
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { continue }
    $text = [IO.File]::ReadAllText($file)
    $updated = [regex]::Replace($text, '("(?:httpUrl|url)"\s*:\s*")[^"]*/rpc(")', { param($m) "$($m.Groups[1].Value)$URL$($m.Groups[2].Value)" })
    if ($updated -ne $text) {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText($file, $updated, $utf8)
    }
}

# A chave fica no .env desta pasta.
$envFile = Join-Path $Root ".env"
$saved = (Test-Path $envFile) -and (Select-String -Path $envFile -Pattern '^DMRPG_KEY=.' -Quiet)

if ($saved) {
    $key = (Select-String -Path $envFile -Pattern '^DMRPG_KEY=').Line -replace '^DMRPG_KEY=', ''
    try {
        Invoke-RestMethod -Method Post -Uri $URL -ContentType "application/json" `
            -Headers @{ Authorization = "Bearer $key" } `
            -Body '{"jsonrpc":"2.0","id":1,"method":"whoami"}' | Out-Null
        Write-Host "Chave confirmada em $Base."
    } catch {
        Write-Host "A chave salva em .env nao foi aceita por $Base."
        Write-Host "Apague a linha DMRPG_KEY do .env e rode /start de novo."
        exit 4
    }
} else {
    $env:DMRPG_URL = $URL
    & (Join-Path $PSScriptRoot "register.ps1")
    if (-not $?) { exit 1 }
}

Write-Host ""
Write-Host "Mesa pronta em $Base."
Write-Host "Feche e reabra o cliente para ele carregar a chave e o endereço, e continue no modo MESA."
