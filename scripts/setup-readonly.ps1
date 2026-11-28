# Torna este clone somente leitura para o repositorio oficial do harness (constitution XIII).
# Windows, PowerShell 5.1, somente ASCII. Idempotente.
# Nao faz commit, nao faz push e nao altera identidade de Git.
$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

$line = Select-String -Path (Join-Path $Root 'harness\upstream.yaml') -Pattern '^official_repo:' -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $line) { Write-Host '[falha] official_repo ausente em harness\upstream.yaml'; exit 1 }
$official = ($line.Line -replace '^official_repo:\s*', '' -replace '\s+#.*$', '').Trim().Trim('"')

function Norm($u) {
    $x = $u.ToLower()
    $x = $x -replace '^git@github\.com:', 'https://github.com/'
    $x = $x -replace '^ssh://git@github\.com/', 'https://github.com/'
    $x = $x -replace '\.git/?$', ''
    $x = $x -replace '/$', ''
    return $x
}

$originUrl = (& git remote get-url origin 2>$null)
if ($LASTEXITCODE -eq 0 -and $originUrl) {
    if ((Norm $originUrl) -eq (Norm $official)) {
        & git remote rename origin upstream
        Write-Host '[ok] origin (oficial) renomeado para upstream'
    }
}

$upUrl = (& git remote get-url upstream 2>$null)
if ($LASTEXITCODE -eq 0 -and $upUrl) {
    & git remote set-url --push upstream DISABLED_read_only_repository
    Write-Host '[ok] push desativado em upstream'
} else {
    Write-Host '[aviso] nenhum remote aponta para o repositorio oficial (nada a bloquear)'
}

& git config core.hooksPath .githooks
Write-Host '[ok] hook pre-push ativo (.githooks)'

$o = (& git remote get-url origin 2>$null)
if ($LASTEXITCODE -eq 0 -and $o) {
    Write-Host '[ok] origin: seu repositorio proprio (configurado)'
} else {
    Write-Host '[pendente] adicione o seu repositorio: git remote add origin <url-do-seu-repositorio>'
    Write-Host '           para receber atualizacoes do oficial: git pull upstream main'
}
