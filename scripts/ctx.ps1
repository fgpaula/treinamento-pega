# Contexto compacto da feature (contexto.md), versao Windows. Mesmos comandos de ctx.sh.
# Uso (sempre assim, por causa da politica de execucao):
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\ctx.ps1 init <pasta>
#   ... append <pasta> "<Secao>" "<texto de uma linha>"
#   ... replace <pasta> "<Secao>" "<texto de uma linha>"
#   ... show | check | checklist <pasta>
# Nunca registra aprovacao de portao (quem aprova e uma pessoa, em status.md). Somente ASCII (PowerShell 5.1).
param([string]$Cmd, [string]$Dir, [string]$Sec, [string]$Txt)
$ErrorActionPreference = 'Stop'
if (-not $Cmd -or -not $Dir) { Write-Host 'uso: ctx.ps1 init|append|replace|show|check|checklist <pasta> [secao] [texto]'; exit 2 }
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$f = Join-Path $Dir 'contexto.md'
$utf8 = New-Object System.Text.UTF8Encoding($false)
function ReadLines($p) { [System.IO.File]::ReadAllLines($p, $utf8) }
function WriteLines($p, $l) { [System.IO.File]::WriteAllLines($p, [string[]]$l, $utf8) }
switch ($Cmd) {
  'init' {
    if (Test-Path $f) { Write-Host "[ok] ja existe: $f"; exit 0 }
    New-Item -ItemType Directory -Force -Path $Dir | Out-Null
    Copy-Item (Join-Path $Root 'specs\_template\contexto.md') $f
    Write-Host "[ok] criado: $f"
  }
  { $_ -in 'append', 'replace' } {
    if (-not (Test-Path $f)) { Write-Host "[falha] $f nao existe; rode init"; exit 1 }
    if (-not $Sec -or -not $Txt) { Write-Host '[falha] informe secao e texto'; exit 2 }
    $lines = @(ReadLines $f)
    $hdr = "## $Sec"
    if (-not ($lines -contains $hdr)) { Write-Host "[falha] secao inexistente: $Sec"; exit 1 }
    $out = New-Object System.Collections.Generic.List[string]
    $insec = $false; $done = $false
    foreach ($l in $lines) {
      if ($l -eq $hdr) { $out.Add($l); $insec = $true; continue }
      if ($l.StartsWith('## ')) { if ($insec -and -not $done) { $out.Add("- $Txt"); $done = $true }; $insec = $false }
      if ($insec -and $Cmd -eq 'replace' -and $l.StartsWith('- ')) { continue }
      $out.Add($l)
    }
    if ($insec -and -not $done) { $out.Add("- $Txt") }
    WriteLines $f $out
    Write-Host "[ok] $Cmd em '$Sec'"
  }
  'show' { Get-Content $f -Encoding UTF8 }
  'check' {
    $lines = @(ReadLines $f); $rc = 0
    if ($lines.Count -gt 40) { Write-Host "[aviso] $($lines.Count) linhas (max 40): resuma"; $rc = 1 }
    if ($lines | Where-Object { $_ -match 'https?://|\.pegademo|\.pegacloud' }) { Write-Host '[aviso] URL ou host no contexto'; $rc = 1 }
    if ($rc -eq 0) { Write-Host "[ok] contexto dentro do limite ($($lines.Count) linhas)" }
    exit $rc
  }
  'checklist' {
    $tot = 0; $ok = 0
    foreach ($c in (Get-ChildItem -Path (Join-Path $Dir 'checklists') -Filter '*.md' -ErrorAction SilentlyContinue)) {
      $ls = @(ReadLines $c.FullName)
      $t = @($ls | Where-Object { $_ -match '^- \[( |x|X)\]' }).Count
      $k = @($ls | Where-Object { $_ -match '^- \[(x|X)\]' }).Count
      Write-Host "$($c.Name): $k/$t"; $tot += $t; $ok += $k
    }
    Write-Host "total: $ok/$tot"
  }
  default { Write-Host "[falha] comando desconhecido: $Cmd"; exit 2 }
}
