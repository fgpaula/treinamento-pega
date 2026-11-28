# Abre o Claude Code no perfil isolado do plugin publico de autoria (infinity-authoring).
# Windows, PowerShell 5.1+. Somente ASCII.
#
# Uso:
#   .\scripts\claude-pega-public.ps1 [-Profile <pasta>] [-DryRun]
#   .\scripts\claude-pega-public.ps1 -Help
#
# Regras:
# - CLAUDE_CONFIG_DIR vale so para o processo do claude. As variaveis de ambiente sao
#   definidas antes de chamar o claude e restauradas em seguida (bloco finally).
# - JAVA_TOOL_OPTIONS vem de harness\local\java-tool-options.txt (uma linha, nao versionado).
#   Nenhum valor de proxy, host, clientId ou token fica neste script.
# - Antes de abrir, confere (somente leitura) que o perfil lista infinity-authoring.
#   Se nao listar, avisa e para sem instalar nada.

param(
    [string]$Profile = (Join-Path $HOME 'claude-profile-pega-public'),
    [switch]$DryRun,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$PluginName = 'infinity-authoring'
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$JavaFile = Join-Path $RepoRoot 'harness\local\java-tool-options.txt'

if ($Help) {
    Get-Content $MyInvocation.MyCommand.Path | Select-Object -Skip 1 -First 12
    exit 0
}

# Caminho para exibir sem o diretorio pessoal.
function Show-Path([string]$p) { return ($p -replace [regex]::Escape($HOME), '~') }

# JAVA_TOOL_OPTIONS: le so a primeira linha. O valor nunca e impresso.
$JavaValue = ''
$JavaStatus = 'ausente (seguindo sem a variavel)'
if (Test-Path $JavaFile) {
    $first = (Get-Content $JavaFile -TotalCount 1)
    if ($null -ne $first) { $JavaValue = $first.Trim() }
    if ($JavaValue -ne '') {
        $JavaStatus = 'definido (valor oculto)'
    } else {
        $JavaStatus = 'arquivo vazio (seguindo sem a variavel)'
    }
} else {
    Write-Host 'aviso: crie harness\local\java-tool-options.txt com uma linha (JAVA_TOOL_OPTIONS do seu ambiente) se a rede exigir; seguindo sem a variavel.'
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host 'claude nao encontrado no PATH.'
    exit 1
}

if ($DryRun) {
    Write-Host 'dry-run (nada sera executado):'
    Write-Host ("  perfil (CLAUDE_CONFIG_DIR): " + (Show-Path $Profile))
    Write-Host ("  JAVA_TOOL_OPTIONS: " + $JavaStatus)
    Write-Host ("  checagem antes de abrir: claude plugin list (perfil) deve mostrar " + $PluginName)
    Write-Host ("  diretorio de trabalho: " + (Show-Path $RepoRoot))
    Write-Host '  comando final: claude'
    exit 0
}

if (-not (Test-Path $Profile)) {
    Write-Host ("o perfil nao existe: " + (Show-Path $Profile) + ". Crie a pasta e siga harness/context/plano-plugin-publico.md, secao 6.1.")
    exit 1
}

# Guarda os valores atuais para restaurar no final.
$OldConfig = $env:CLAUDE_CONFIG_DIR
$OldJava = $env:JAVA_TOOL_OPTIONS
try {
    $env:CLAUDE_CONFIG_DIR = $Profile

    # Checagem somente leitura: o perfil precisa listar o plugin publico.
    $list = (& claude plugin list 2>&1 | Out-String)
    if ($list -notmatch [regex]::Escape($PluginName)) {
        Write-Host ("aviso: o perfil " + (Show-Path $Profile) + " nao lista " + $PluginName + ". Parando; nada foi instalado.")
        exit 1
    }

    if ($JavaValue -ne '') { $env:JAVA_TOOL_OPTIONS = $JavaValue }

    Set-Location $RepoRoot
    & claude
}
finally {
    $env:CLAUDE_CONFIG_DIR = $OldConfig
    $env:JAVA_TOOL_OPTIONS = $OldJava
}
