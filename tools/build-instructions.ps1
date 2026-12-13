param([switch]$Check)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Src = Join-Path $Root "instructions/dmrpg.md"
$Header = "Generated from instructions/dmrpg.md by tools/build-instructions.sh. Do not edit."
$Utf8 = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path -LiteralPath $Src -PathType Leaf)) {
    Write-Error "missing $Src"
    exit 1
}
$body = [IO.File]::ReadAllText($Src, $Utf8)
$body = $body -replace "`r`n", "`n"
$body = $body -replace "`r", "`n"
if ($body.Length -eq 0) {
    Write-Error "empty $Src"
    exit 1
}
if (-not $body.EndsWith("`n")) {
    $body += "`n"
}

$faithful = "$Header`n`n$body"
$claude = "$Header`n`n@AGENTS.md`n"
$mdc = "---`nalwaysApply: true`n---`n`n$Header`n`n$body"

$targets = @(
    @{ Path = "AGENTS.md"; Content = $faithful },
    @{ Path = "CLAUDE.md"; Content = $claude },
    @{ Path = "GEMINI.md"; Content = $faithful },
    @{ Path = ".github/copilot-instructions.md"; Content = $faithful },
    @{ Path = ".cursor/rules/dmrpg.mdc"; Content = $mdc }
)

if ($Check) {
    $failed = $false
    foreach ($target in $targets) {
        $path = Join-Path $Root $target.Path
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            Write-Host "out of date: $($target.Path)"
            $failed = $true
            continue
        }
        $current = [IO.File]::ReadAllText($path, $Utf8)
        if ($current -ne $target.Content) {
            Write-Host "out of date: $($target.Path)"
            $failed = $true
        }
    }
    if ($failed) { exit 1 }
    exit 0
}

foreach ($target in $targets) {
    $path = Join-Path $Root $target.Path
    $dir = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [IO.File]::WriteAllText($path, $target.Content, $Utf8)
}
