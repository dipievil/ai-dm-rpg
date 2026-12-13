param([switch]$Check)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Src = Join-Path $Root "instructions/dmrpg.md"
$CmdDir = Join-Path $Root "commands"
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

# Commands: each commands/<name>.md becomes the native command of every client
# that reads commands from the project folder.
if (Test-Path -LiteralPath $CmdDir -PathType Container) {
    foreach ($file in (Get-ChildItem -LiteralPath $CmdDir -Filter "*.md" | Sort-Object Name)) {
        $name = $file.BaseName
        $text = [IO.File]::ReadAllText($file.FullName, $Utf8)
        $text = $text -replace "`r`n", "`n"
        $text = $text -replace "`r", "`n"
        $match = [regex]::Match($text, "(?s)^---\n(.*?)\n---\n(.*)$")
        if (-not $match.Success) {
            Write-Error "missing frontmatter: $($file.FullName)"
            exit 1
        }
        $front = $match.Groups[1].Value
        $cmdBody = $match.Groups[2].Value.TrimStart("`n")
        if (-not $cmdBody.EndsWith("`n")) {
            $cmdBody += "`n"
        }
        $desc = ([regex]::Match($front, "(?m)^description:\s*(.+)$")).Groups[1].Value.Trim()
        if (-not $desc) {
            Write-Error "missing description: $($file.FullName)"
            exit 1
        }
        if (-not $cmdBody.Trim()) {
            Write-Error "empty command body: $($file.FullName)"
            exit 1
        }
        $note = "<!-- Generated from commands/$name.md by tools/build-instructions.sh. Do not edit. -->"

        $targets += @{ Path = ".opencode/commands/$name.md"; Content = "---`ndescription: $desc`n---`n`n$note`n`n$cmdBody" }
        $targets += @{ Path = ".claude/commands/$name.md"; Content = "---`ndescription: $desc`n---`n`n$note`n`n$cmdBody" }
        $targets += @{ Path = ".github/prompts/$name.prompt.md"; Content = "---`ndescription: $desc`nmode: agent`n---`n`n$note`n`n$cmdBody" }
        $targets += @{ Path = ".gemini/commands/$name.toml"; Content = "# Generated from commands/$name.md by tools/build-instructions.sh. Do not edit.`ndescription = `"$desc`"`n`nprompt = '''`n$cmdBody'''`n" }
    }
}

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
