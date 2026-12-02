# Checagem de ferramentas locais do preflight no Windows (somente leitura, sem rede).
# Equivalente a scripts/preflight-tools.sh. Compativel com o PowerShell 5.1 do Windows 11.
# Uso:  powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\preflight-tools.ps1 [-Json]
# O -ExecutionPolicy Bypass vale so para este processo; nao altera a politica da maquina (KI-017).
# Severidade: req (obrigatorio), rec (recomendado), opt (informativo).
# Status: OK | MISSING | OUTDATED | NEEDS_USER_ACTION | NOT_APPLICABLE
# Arquivo mantido em ASCII de proposito (PowerShell 5.1 le UTF-8 sem BOM como ANSI).
# Status do arquivo: NAO TESTADO em maquina real ate a primeira validacao no Windows.

param([switch]$Json)

$ErrorActionPreference = 'SilentlyContinue'
$Root = Split-Path -Parent $PSScriptRoot
$script:items = @()
$script:fails = 0

function Add-Item($id, $status, $sev, $detail, $ki) {
    $script:items += [pscustomobject]@{ id = $id; status = $status; severity = $sev; detail = $detail }
    if ($status -ne 'OK' -and $status -ne 'NOT_APPLICABLE' -and $sev -eq 'req') { $script:fails++ }
    if (-not $Json) {
        if ($status -eq 'OK') { $tag = '[ok]   ' }
        elseif ($status -eq 'NOT_APPLICABLE') { $tag = '[n/a]  ' }
        elseif ($sev -eq 'req') { $tag = '[falha]' }
        elseif ($sev -eq 'rec') { $tag = '[aviso]' }
        else { $tag = '[info] ' }
        $suffix = ''
        if ($ki) { $suffix = " (ver $ki)" }
        Write-Host ("{0} {1}: {2}{3}" -f $tag, $id, $detail, $suffix)
    }
}

# Executa de verdade e devolve codigo e saida; nao basta o nome existir (o atalho do python na Store engana o Get-Command).
function Test-Exec($cmdline) {
    $out = & cmd.exe /c "$cmdline 2>&1"
    return @{ Code = $LASTEXITCODE; Out = (($out | Out-String).Trim()) }
}

function Find-Fallback($paths) {
    foreach ($p in $paths) {
        $r = Get-ChildItem -Path $p -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($r) { return $r.FullName }
    }
    return $null
}

function Get-Major($v) {
    if ($v -match '^1\.(\d+)') { return [int]$Matches[1] }
    if ($v -match '^(\d+)') { return [int]$Matches[1] }
    return 0
}

function Check-Tool($id, $cmdline, $sev, $fallbacks, $wingetId, $ki) {
    $r = Test-Exec $cmdline
    if ($r.Code -eq 0 -and $r.Out) {
        $first = ($r.Out -split "`n")[0].Trim()
        Add-Item $id 'OK' $sev $first $null
        return $true
    }
    $fb = $null
    if ($fallbacks) { $fb = Find-Fallback $fallbacks }
    if ($fb) {
        Add-Item $id 'NEEDS_USER_ACTION' $sev 'instalado, mas fora do PATH deste terminal: feche e reabra o VS Code e o terminal; nao reinstale' 'KI-021'
    } else {
        Add-Item $id 'MISSING' $sev ("nao encontrado: winget install --id $wingetId -e --source winget") $ki
    }
    return $false
}

if (-not $Json) { Write-Host 'Preflight de ferramentas, Windows (somente leitura)' }

# 1. Sistema
if ($env:OS -eq 'Windows_NT') {
    $arch = $env:PROCESSOR_ARCHITECTURE
    Add-Item 'os' 'OK' 'req' ("Windows " + [Environment]::OSVersion.Version.ToString() + " " + $arch) $null
} else {
    Add-Item 'os' 'NOT_APPLICABLE' 'req' 'este script e para Windows; no macOS/Linux use scripts/preflight-tools.sh' $null
}

# 2. Git, GitHub CLI
$gitOk = Check-Tool 'git' 'git --version' 'req' @('C:\Program Files\Git\cmd\git.exe', 'C:\Program Files (x86)\Git\cmd\git.exe', "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe") 'Git.Git' 'KI-013'
$ghOk = Check-Tool 'gh' 'gh --version' 'req' @('C:\Program Files\GitHub CLI\gh.exe', "$env:LOCALAPPDATA\Programs\GitHub CLI\gh.exe") 'GitHub.cli' 'KI-013'
if ($ghOk) {
    $a = Test-Exec 'gh auth status'
    if ($a.Code -eq 0) { Add-Item 'gh-auth' 'OK' 'req' 'autenticado' $null }
    else { Add-Item 'gh-auth' 'NEEDS_USER_ACTION' 'req' 'nao autenticado: rode gh auth login' 'KI-016' }
}
if ($gitOk) {
    $n = Test-Exec 'git config user.name'; $e = Test-Exec 'git config user.email'
    if ($n.Out -and $e.Out) { Add-Item 'git-identidade' 'OK' 'req' 'user.name e user.email configurados' $null }
    else { Add-Item 'git-identidade' 'NEEDS_USER_ACTION' 'req' 'configure git user.name e user.email' 'KI-019' }

    # Repositorio oficial somente leitura (constitution XIII): nenhum remote pode permitir push para o oficial.
    $upFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'harness\upstream.yaml'
    $upLine = Select-String -Path $upFile -Pattern '^official_repo:' -ErrorAction SilentlyContinue | Select-Object -First 1
    $inRepo = Test-Exec 'git rev-parse --is-inside-work-tree'
    if ($upLine -and $inRepo.Code -eq 0) {
        $official = ($upLine.Line -replace '^official_repo:\s*', '' -replace '\s+#.*$', '').Trim().Trim('"')
        $normOff = ($official.ToLower() -replace '^git@github\.com:', 'https://github.com/' -replace '\.git/?$', '' -replace '/$', '')
        $bad = @()
        foreach ($r in (((Test-Exec 'git remote').Out) -split "\r?\n" | Where-Object { $_ })) {
            $pu = (Test-Exec ("git remote get-url --push " + $r.Trim())).Out
            if ($pu) {
                $normPu = ($pu.Trim().ToLower() -replace '^git@github\.com:', 'https://github.com/' -replace '\.git/?$', '' -replace '/$', '')
                if ($normPu -eq $normOff) { $bad += $r.Trim() }
            }
        }
        if ($bad.Count -eq 0) { Add-Item 'repo-somente-leitura' 'OK' 'req' 'nenhum remote permite push para o repositorio oficial' $null }
        elseif ($env:HARNESS_MAINTAINER -eq '1') { Add-Item 'repo-somente-leitura' 'OK' 'req' 'modo mantenedor (HARNESS_MAINTAINER=1)' $null }
        else { Add-Item 'repo-somente-leitura' 'NEEDS_USER_ACTION' 'req' ('o remote ' + ($bad -join ', ') + ' permite push para o repositorio oficial: rode .\scripts\setup-readonly.ps1 e use o seu repositorio proprio') 'KI-023' }
        $hp = (Test-Exec 'git config core.hooksPath').Out
        if ($hp -and $hp.Trim() -eq '.githooks') { Add-Item 'hook-pre-push' 'OK' 'rec' 'core.hooksPath = .githooks' $null }
        else { Add-Item 'hook-pre-push' 'NEEDS_USER_ACTION' 'rec' 'hook pre-push inativo: rode .\scripts\setup-readonly.ps1' 'KI-023' }
    }
}

# 3. Java 17+ (le a linha com version "..."; ignora "Picked up JAVA_TOOL_OPTIONS")
$j = Test-Exec 'java -version'
$jv = $null
foreach ($line in ($j.Out -split "`n")) { if ($line -match 'version "([^"]+)"') { $jv = $Matches[1]; break } }
if ($j.Code -eq 0 -and $jv) {
    if ((Get-Major $jv) -ge 17) { Add-Item 'java' 'OK' 'req' $jv $null }
    else { Add-Item 'java' 'OUTDATED' 'req' ("versao $jv; e preciso 17 ou superior: winget install --id EclipseAdoptium.Temurin.21.JDK -e --source winget") 'KI-014' }
} else {
    $jfb = Find-Fallback @('C:\Program Files\Eclipse Adoptium\*\bin\java.exe', 'C:\Program Files\Java\*\bin\java.exe')
    if ($jfb) { Add-Item 'java' 'NEEDS_USER_ACTION' 'req' 'instalado, mas fora do PATH deste terminal: feche e reabra o VS Code e o terminal' 'KI-021' }
    else { Add-Item 'java' 'MISSING' 'req' 'nao encontrado: winget install --id EclipseAdoptium.Temurin.21.JDK -e --source winget' 'KI-014' }
}

# 4. Python real (o atalho da Microsoft Store nao conta), uv/pipx, specify
$py = Test-Exec 'python --version'
$pyOk = ($py.Code -eq 0 -and $py.Out -match '^Python 3')
if (-not $pyOk) { $py = Test-Exec 'py --version'; $pyOk = ($py.Code -eq 0 -and $py.Out -match '^Python 3') }
$uvr = Test-Exec 'uv --version'; $pxr = Test-Exec 'pipx --version'
if ($uvr.Code -eq 0) { Add-Item 'uv-ou-pipx' 'OK' 'req' 'uv disponivel' $null }
elseif ($pxr.Code -eq 0) { Add-Item 'uv-ou-pipx' 'OK' 'req' 'pipx disponivel' $null }
else {
    $uvfb = Find-Fallback @("$env:USERPROFILE\.local\bin\uv.exe", "$env:LOCALAPPDATA\Microsoft\WinGet\Links\uv.exe", "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\astral-sh.uv*\uv.exe")
    if ($uvfb) { Add-Item 'uv-ou-pipx' 'NEEDS_USER_ACTION' 'req' 'uv instalado, mas fora do PATH deste terminal: feche e reabra o VS Code e o terminal; nao reinstale' 'KI-021' }
    else { Add-Item 'uv-ou-pipx' 'MISSING' 'req' 'instale o uv: winget install --id astral-sh.uv -e --source winget' 'KI-013' }
}
$sp = Test-Exec 'specify --version'
$specOk = ($sp.Code -eq 0)
if ($pyOk) { Add-Item 'python' 'OK' 'req' (($py.Out -split "`n")[0].Trim()) $null }
elseif ($specOk) { Add-Item 'python' 'OK' 'req' 'sem python real no PATH, mas o specify ja esta instalado com o proprio Python' $null }
else {
    $pyfb = Find-Fallback @("$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe", "$env:LOCALAPPDATA\Programs\Python\Launcher\py.exe")
    if ($pyfb) { Add-Item 'python' 'NEEDS_USER_ACTION' 'req' 'Python instalado, mas fora do PATH deste terminal: feche e reabra o VS Code e o terminal; nao reinstale' 'KI-021' }
    else { Add-Item 'python' 'MISSING' 'req' 'nao ha Python real (o atalho da Microsoft Store nao conta); o uv pode trazer o proprio' 'KI-013' }
}
if ($specOk) { Add-Item 'specify' 'OK' 'req' (($sp.Out -split "`n")[0].Trim()) $null }
else {
    $spfb = Find-Fallback @("$env:USERPROFILE\.local\bin\specify.exe")
    if ($spfb) { Add-Item 'specify' 'NEEDS_USER_ACTION' 'req' 'specify instalado, mas fora do PATH deste terminal: feche e reabra o VS Code e o terminal; nao reinstale' 'KI-021' }
    else { Add-Item 'specify' 'MISSING' 'req' 'CLI do Spec Kit nao encontrado (obrigatorio): uv tool install specify-cli' 'KI-013' }
}

# 5. Git Bash e dependencias dos scripts do Spec Kit dentro dele (jq, python3)
$bash = Find-Fallback @('C:\Program Files\Git\bin\bash.exe', 'C:\Program Files (x86)\Git\bin\bash.exe', "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe")
if ($bash) {
    Add-Item 'git-bash' 'OK' 'req' ("Git Bash encontrado: " + $bash) $null
    # Sem aspas duplas dentro do comando: o PowerShell 5.1 as perde ao chamar um executavel nativo (bash.exe).
    # O Spec Kit (common.sh, _python3_command) aceita python3, python ou "py -3"; o jq e o leitor principal de JSON.
    $inner = & $bash -lc 'command -v jq >/dev/null 2>&1 && echo JQ; if python3 --version >/dev/null 2>&1; then echo PYR=python3; elif python --version >/dev/null 2>&1; then echo PYR=python; elif py -3 --version >/dev/null 2>&1; then echo PYR=py-3; fi' 2>&1 | Out-String
    if ($inner -match 'JQ') { Add-Item 'jq' 'OK' 'req' 'jq disponivel no Git Bash' $null }
    else {
        $jqfb = Find-Fallback @("$env:LOCALAPPDATA\Microsoft\WinGet\Links\jq.exe", "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\jqlang.jq*\jq.exe")
        if ($jqfb) { Add-Item 'jq' 'NEEDS_USER_ACTION' 'req' 'jq instalado, mas fora do PATH do Git Bash deste terminal: feche e reabra o VS Code e o terminal; nao reinstale' 'KI-021' }
        else { Add-Item 'jq' 'MISSING' 'req' 'jq nao encontrado no Git Bash (scripts do Spec Kit): winget install --id jqlang.jq -e --source winget' 'KI-019' }
    }
    if ($inner -match 'PYR=(\S+)') { Add-Item 'python-no-bash' 'OK' 'rec' ("rota Python no Git Bash: " + $Matches[1]) $null }
    else { Add-Item 'python-no-bash' 'MISSING' 'rec' 'sem rota Python no Git Bash (python3, python ou py -3); so afeta recursos de extensoes e presets do Spec Kit, nao o fluxo basico' 'KI-022' }
} else {
    Add-Item 'git-bash' 'MISSING' 'req' 'Git Bash nao encontrado; instale o Git for Windows (Git.Git)' 'KI-013'
}

# 6. Repositorio: pasta nao sincronizada, arquivos do Spec Kit, skills por cliente
if ($Root -match 'OneDrive|iCloud|Dropbox|Google Drive|GoogleDrive') {
    Add-Item 'pasta-sincronizada' 'NEEDS_USER_ACTION' 'rec' 'o repositorio esta em pasta sincronizada; mova-o para uma pasta local (ex.: C:\Users\<voce>\Projetos)' 'KI-015'
} else { Add-Item 'pasta-sincronizada' 'OK' 'rec' 'repositorio em pasta local' $null }

$must = @('.specify\integration.json', '.specify\init-options.json', '.specify\memory\constitution.md', '.specify\workflows\workflow-registry.json',
          '.specify\scripts\bash\common.sh', '.specify\scripts\bash\create-new-feature.sh', '.specify\scripts\bash\setup-plan.sh',
          '.specify\templates\spec-template.md', '.specify\templates\plan-template.md', '.specify\templates\tasks-template.md')
$miss = @(); foreach ($f in $must) { if (-not (Test-Path (Join-Path $Root $f))) { $miss += $f } }
if ($miss.Count -eq 0) { Add-Item 'speckit-arquivos' 'OK' 'req' 'scripts, templates e estado presentes' $null }
else { Add-Item 'speckit-arquivos' 'MISSING' 'req' ('ausentes: ' + ($miss -join ', ')) 'KI-019' }

foreach ($d in @('.github\skills', '.claude\skills', '.agents\skills')) {
    $cnt = @(Get-ChildItem -Path (Join-Path $Root $d) -Directory -Filter 'speckit-*' -ErrorAction SilentlyContinue).Count
    if ($cnt -gt 0) { Add-Item ("speckit-skills:" + $d) 'OK' 'req' "$cnt skills speckit-*" $null }
    else { Add-Item ("speckit-skills:" + $d) 'MISSING' 'req' 'sem speckit-* neste cliente' 'KI-018' }
}

# 7. Clientes (opcionais; so o cliente em uso importa)
foreach ($c in @('code', 'copilot', 'codex', 'claude')) {
    # Clientes sao opcionais: so procurar o comando (executar copilot --version dispara uma extracao lenta de ~15 s).
    if (Get-Command $c -ErrorAction SilentlyContinue) { Add-Item ("cliente:" + $c) 'OK' 'opt' 'comando encontrado' $null }
    else { Add-Item ("cliente:" + $c) 'MISSING' 'opt' 'nao encontrado (so e necessario o cliente em uso)' $null }
}

if ($Json) {
    $ok = ($script:fails -eq 0)
    @{ schema = 1; ok = $ok; items = $script:items } | ConvertTo-Json -Depth 4
} else {
    Write-Host ''
    if ($script:fails -eq 0) { Write-Host 'Resultado: ferramentas sem pendencias obrigatorias.' }
    else { Write-Host ("Resultado: " + $script:fails + " pendencia(s) obrigatoria(s). Consulte harness/knowledge/INDEX.md (skill pega-troubleshoot).") }
}
if ($script:fails -eq 0) { exit 0 } else { exit 1 }
