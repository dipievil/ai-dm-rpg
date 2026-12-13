param([switch]$Local, [string]$Url)

# Configura a mesa: confere o servidor, aponta o cliente para ele, cria a chave
# quando falta e deixa o jogador pronto para a primeira cena. Com a mesa já
# configurada e respondendo, só confirma e devolve o jogador ao MESA.
#
# Uso:
#   .\scripts\start.ps1                    mesa atual, ou servidor oficial se não houver
#   .\scripts\start.ps1 -Local             servidor local em http://127.0.0.1:8787/rpc
#   .\scripts\start.ps1 -Local HOST        outro servidor, com ou sem esquema e /rpc

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Official = if ($env:DMRPG_OFFICIAL_URL) { $env:DMRPG_OFFICIAL_URL } else { "https://dmrpg.dipiapps.tec.br/rpc" }
$LocalDefault = if ($env:DMRPG_LOCAL_URL) { $env:DMRPG_LOCAL_URL } else { "http://127.0.0.1:8787/rpc" }
$OfficialMessage = "Servidor indisponível. Use '/start-local' para configurar uma sessão local"
$Configs = @("opencode.json", ".mcp.json", ".cursor/mcp.json", ".gemini/settings.json")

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

$envFile = Join-Path $Root ".env"
$saved = (Test-Path $envFile) -and (Select-String -Path $envFile -Pattern '^DMRPG_KEY=.' -Quiet)
$key = ""
if ($saved) {
    $key = (Select-String -Path $envFile -Pattern '^DMRPG_KEY=').Line -replace '^DMRPG_KEY=', ''
}

function Test-Key([string]$Target, [string]$Value) {
    try {
        Invoke-RestMethod -Method Post -Uri $Target -ContentType "application/json" `
            -Headers @{ Authorization = "Bearer $Value" } `
            -Body '{"jsonrpc":"2.0","id":1,"method":"whoami"}' | Out-Null
        return $true
    } catch {
        return $false
    }
}

# URL que o cliente está usando hoje.
$current = ""
foreach ($relative in $Configs) {
    $file = Join-Path $Root $relative
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { continue }
    $text = [IO.File]::ReadAllText($file)
    $m = [regex]::Match($text, '"(?:httpUrl|url)"\s*:\s*"([^"]*/rpc)"')
    if ($m.Success) {
        $current = $m.Groups[1].Value
        break
    }
}

# Mesa já configurada: /start não troca de servidor por baixo do jogador.
if (-not $Local -and $saved -and $current -and (Test-Key $current $key)) {
    Write-Host "Mesa já configurada em $($current.Substring(0, $current.Length - 4)). Continue no modo MESA."
    exit 0
}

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
foreach ($relative in $Configs) {
    $file = Join-Path $Root $relative
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { continue }
    $text = [IO.File]::ReadAllText($file)
    $updated = [regex]::Replace($text, '("(?:httpUrl|url)"\s*:\s*")[^"]*/rpc(")', { param($m) "$($m.Groups[1].Value)$URL$($m.Groups[2].Value)" })
    if ($updated -ne $text) {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText($file, $updated, $utf8)
    }
}

if ($saved) {
    if (-not (Test-Key $URL $key)) {
        Write-Host "A chave salva em .env nao foi aceita por $Base."
        Write-Host "Apague a linha DMRPG_KEY do .env e rode /start de novo."
        exit 4
    }
    Write-Host "Chave confirmada em $Base."
} else {
    $env:DMRPG_URL = $URL
    & (Join-Path $PSScriptRoot "register.ps1")
    if (-not $?) { exit 1 }
}

Write-Host ""
Write-Host "Mesa pronta em $Base."
Write-Host "Feche e reabra o cliente para ele carregar a chave e o endereço, e continue no modo MESA."
