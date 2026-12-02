# Hook preToolUse do harness (Windows). Equivalente de gate-check.sh. Camada 4: reforco, nunca a unica barreira.
# Modo: HARNESS_HOOK_MODE=warn (padrao: registra) | deny (nega com motivo).
# Regras: G1 escrita no Pega exige Portao 3 aprovado por pessoa e decisao de branch != pendente em specs/*/status.md;
#         G2 4a leitura de skill seguida; G3 7a busca (search/list-rules) seguida.
# Falha segura: qualquer erro interno => sai 0 sem negar. Arquivo somente ASCII de proposito (PowerShell 5.1).
$ErrorActionPreference = "Stop"
try {
  $mode = if ($env:HARNESS_HOOK_MODE) { $env:HARNESS_HOOK_MODE } else { "warn" }
  $root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
  $dir = Join-Path $root "harness\local"
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $stateFile = Join-Path $dir "hook-state.local"
  $logFile = Join-Path $dir "hook-gate.local.log"
  $in = [Console]::In.ReadToEnd()
  $tool = ""; $sid = ""
  if ($in -match '"toolName"\s*:\s*"([^"]*)"') { $tool = $Matches[1] }
  if ($in -match '"sessionId"\s*:\s*"([^"]*)"') { $sid = $Matches[1] }
  if (-not $tool) { exit 0 }
  $short = $tool -replace '^pega-infinity-authoring-', ''

  function Finish($rule, $reason) {
    Add-Content -Path $logFile -Value ("{0} {1} {2} {3}" -f (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ"), $mode, $rule, $short) -Encoding UTF8
    if ($mode -eq "deny") {
      Write-Output ('{{"permissionDecision":"deny","permissionDecisionReason":"[harness {0}] {1}"}}' -f $rule, $reason)
    }
    exit 0
  }

  # estado por sessao: SID, contador de skills, contador de buscas, ultima ferramenta
  $st = @()
  if (Test-Path $stateFile) { $st = @(Get-Content $stateFile -ErrorAction SilentlyContinue) }
  if ($st.Count -lt 1 -or $st[0] -ne $sid) { $st = @($sid, "0", "0", "") }
  while ($st.Count -lt 4) { $st += "" }
  $sk = 0; $rd = 0
  [void][int]::TryParse($st[1], [ref]$sk); [void][int]::TryParse($st[2], [ref]$rd)
  $last = $st[3]
  function Save { Set-Content -Path $stateFile -Value @($sid, "$sk", "$rd", $last) -Encoding UTF8 }

  $key = $short
  if ($env:HARNESS_HOOK_TEST_WRITE_TOOL -and $short -eq $env:HARNESS_HOOK_TEST_WRITE_TOOL) { $key = "create-rule" }

  switch -Regex ($key) {
    '^(create-rule|update-rule|copy-rule|create-case|perform-action)$' {
      $sf = Get-ChildItem -Path (Join-Path $root "specs") -Filter "status.md" -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -notmatch '_template' } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
      if (-not $sf) { Finish "G1" "escrita no Pega sem specs/<id>/status.md. Conclua spec, clarify e plano aprovado antes de escrever." }
      $lines = @(Get-Content $sf.FullName -Encoding UTF8)
      if ($lines | Where-Object { $_ -match '^\|\s*Port.o [123]' }) {
        $l3 = $lines | Where-Object { $_ -match '^\|\s*Port.o 3' } | Select-Object -First 1
        $p3 = ""; $d3 = ""
        if ($l3) { $parts = $l3.Split('|'); if ($parts.Count -gt 2) { $p3 = $parts[2].Trim() }; if ($parts.Count -gt 3) { $d3 = $parts[3].Trim() } }
        if (-not $p3) { Finish "G1" "portao 3 (Tasks + Analyze) sem aprovacao registrada em status.md. Passe pelos portoes 1, 2 e 3 antes de escrever no Pega." }
        if (-not $d3) { Finish "G1" "portao 3 sem data em status.md (coluna Data). Registre nome e data da pessoa antes de escrever no Pega." }
        if ($p3 -match 'claude|copilot|agente|agent|gpt|assistant|modelo|(^|[^a-zA-Z])auto([^a-zA-Z]|$)|^ia$') {
          Finish "G1" "portao 3 registrado com nome de agente ($p3). A aprovacao tem de ser de uma pessoa."
        }
      } elseif (-not ($lines | Where-Object { $_ -match '^\|\s*4\. Plano de authoring\s*\|\s*[^|\s]' })) {
        Finish "G1" "plano de authoring sem aprovacao registrada em status.md (linha 4. Plano de authoring, coluna Quem). Nao escreva no Pega."
      }
      if ($lines | Where-Object { $_ -match 'Decis.o de branch[^|]*\|\s*pendente' }) {
        Finish "G1" "decisao de branch (nova ou reutilizar) pendente em status.md. Nao escreva no Pega."
      }
      if ($lines | Where-Object { $_ -match 'Dados necess.{1,2}rios no ambiente[^|]*\|\s*pendente' }) {
        Finish "G1" "dados necessarios no ambiente pendentes em status.md (nao se aplica, ok ou manual). Nao escreva no Pega."
      }
      $sk = 0; $rd = 0; $last = $short; Save
    }
    '^skill$' {
      $sk++; $last = "skill"; Save
      if ($sk -gt 3) { Finish "G2" "$sk leituras de skill seguidas sem chamar ferramenta. Chame a ferramenta do Pega ou responda a pessoa." }
    }
    '^(search|list-rules)$' {
      $sk = 0
      if ($last -eq "search" -or $last -eq "list-rules") { $rd++ } else { $rd = 1 }
      $last = $short; Save
      if ($rd -gt 6) { Finish "G3" "$rd buscas seguidas (search/list-rules). Orcamento esgotado: registre 'nao verificado' ou pergunte a pessoa." }
    }
    default {
      $sk = 0
      if ($short -match '^(get-rule|get-application|list-application-objects|list-available-applications)$') { $rd = 0 }
      $last = $short; Save
    }
  }
} catch { }
exit 0
