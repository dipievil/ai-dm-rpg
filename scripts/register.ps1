param([string]$Name = $env:DMRPG_NAME)

# Cria a conta do jogador, guarda a chave no .env desta mesa e imprime o codigo
# de recuperacao. Roda fora do cliente de IA: a chave nunca passa pelo agente.

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Url = if ($env:DMRPG_URL) { $env:DMRPG_URL } else { "https://dmrpg.dipiapps.tec.br/rpc" }

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
} catch {
    # PowerShell 7 ja negocia TLS sozinho.
}

# Uma mesa tem uma chave. Rodar de novo com chave salva criaria outra conta e a
# anterior ficaria inacessivel.
$envFile = Join-Path $Root ".env"
if ((Test-Path $envFile) -and (Select-String -Path $envFile -Pattern '^DMRPG_KEY=.' -Quiet)) {
    Write-Error "ja existe uma chave em $envFile; apague a linha DMRPG_KEY para criar outra conta"
    exit 1
}

$body = @{
    jsonrpc = "2.0"
    id      = 1
    method  = "register"
    params  = @{ name = "$Name" }
} | ConvertTo-Json -Depth 4 -Compress

try {
    $resp = Invoke-RestMethod -Method Post -Uri $Url -ContentType "application/json" -Body ([Text.Encoding]::UTF8.GetBytes($body))
} catch {
    Write-Error "nao foi possivel falar com $Url : $($_.Exception.Message)"
    exit 1
}

if ($resp.error) {
    if ("$($resp.error.message)" -match "invalid params") {
        Write-Host "o servidor respondeu sem mundo: a base precisa do seed (make seed, em docs/operation/instalacao.md)."
    }
    Write-Error "o servidor recusou o registro: $($resp.error.message)"
    exit 1
}

$key = $resp.result.key
$recovery = $resp.result.recovery_code
if (-not $key) {
    Write-Error "resposta sem chave do servidor"
    exit 1
}

& (Join-Path $PSScriptRoot "save-key.ps1") $key
$saved = (Test-Path $envFile) -and (Select-String -Path $envFile -Pattern '^DMRPG_KEY=.' -Quiet)
if (-not $saved) {
    Write-Error "nao foi possivel gravar a chave"
    exit 1
}

Write-Host ""
Write-Host "Codigo de recuperacao: $recovery"
Write-Host ""
Write-Host "Guarde o codigo fora do jogo: e a unica forma de reaver a conta. Nao mande a"
Write-Host "chave nem o codigo para o mestre, para o chat ou para uma captura de tela."
Write-Host "Abra o cliente de IA pelo terminal, na pasta da mesa, para ele ler o .env."
