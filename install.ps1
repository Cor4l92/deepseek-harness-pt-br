# =============================================================================
# dsh-ptbr - instalador da traducao Portugues (Brasil) para o DeepSeek Harness
#
# Aplica os dicionarios pt-BR aos pacotes @deepseek-ai do seu Harness.
# Cria um backup antes de sobrescrever qualquer arquivo.
#
# Uso:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
#
# Opcoes:
#   -Target <dir>   caminho da pasta node_modules/@deepseek-ai a ser modificada
#   -SkipBackup     nao criar backup (use por sua conta e risco)
# =============================================================================

param(
    [string]$Target = "",
    [switch]$SkipBackup
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$filesDir = Join-Path $scriptDir "files"

Write-Host ""
Write-Host "=== dsh-ptbr - Traducao Portugues (Brasil) ===" -ForegroundColor Cyan

# 1) Descobrir onde esta o node_modules/@deepseek-ai
$candidates = @()

if ($Target -ne "") {
    $candidates += $Target
} else {
    # Local padrao do Harness: $DSH_HOME/profiles/node_modules/@deepseek-ai
    $dshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $HOME ".dsh" }
    $candidates += (Join-Path $dshHome "profiles\node_modules\@deepseek-ai")

    # Cache do npx (instalacao via `npx @deepseek-ai/dsh`)
    $npxRoot = Join-Path $env:LOCALAPPDATA "npm-cache\_npx"
    if (Test-Path $npxRoot) {
        Get-ChildItem $npxRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $candidates += (Join-Path $_.FullName "node_modules\@deepseek-ai")
        }
    }

    # Instalacao global via npm
    $candidates += (Join-Path $env:APPDATA "npm\node_modules\@deepseek-ai")
}

$targetDir = $null
foreach ($c in $candidates) {
    if (Test-Path (Join-Path $c "dsh-client-locale\lib\client.js")) {
        $targetDir = $c
        break
    }
}

if (-not $targetDir) {
    Write-Host "ERRO: nao encontrei a pasta @deepseek-ai do DeepSeek Harness." -ForegroundColor Red
    Write-Host "Passe o caminho manualmente:  .\install.ps1 -Target 'C:\...\node_modules\@deepseek-ai'" -ForegroundColor Yellow
    exit 1
}

Write-Host "Pasta alvo: $targetDir" -ForegroundColor Green

# 2) Backup (exceto se -SkipBackup)
$backupDir = Join-Path $scriptDir (".backup-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
if (-not $SkipBackup) {
    Write-Host "Criando backup em: $backupDir" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

    Get-ChildItem $filesDir -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($filesDir.Length + 1)
        $orig = Join-Path $targetDir $rel
        if (Test-Path $orig) {
            $dest = Join-Path $backupDir $rel
            New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
            Copy-Item $orig $dest -Force
        }
    }
}

# 3) Copiar os arquivos traduzidos
$copied = 0
Get-ChildItem $filesDir -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($filesDir.Length + 1)
    $dest = Join-Path $targetDir $rel
    New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
    Copy-Item $_.FullName $dest -Force
    $copied++
}

Write-Host "Arquivos traduzidos aplicados: $copied" -ForegroundColor Green

# 4) Dica sobre ativar o idioma
Write-Host ""
Write-Host "Pronto!" -ForegroundColor Cyan
Write-Host "Para ativar o Portugues:"
Write-Host "  1. Abra o DeepSeek Harness (dsh web) e va em Configuracoes > Idioma"
Write-Host "  2. Selecione 'Portugues (Brasil)'"
Write-Host "  ou edite o arquivo settings.yaml do Harness e defina:"
Write-Host "      locale:"
Write-Host "        preference: pt"
Write-Host ""
if (-not $SkipBackup) {
    Write-Host "Backup dos originais: $backupDir" -ForegroundColor Yellow
    Write-Host "Para reverter: copie o conteudo da pasta de backup de volta." -ForegroundColor Yellow
}
