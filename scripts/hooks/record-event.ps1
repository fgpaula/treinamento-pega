# Hook GRAVADOR (Windows). Somente observa; nunca nega, nunca escreve no stdout, sempre sai 0.
param([string]$Event = "desconhecido")
try {
  $root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
  $dir = Join-Path $root "harness\local"
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $payload = [Console]::In.ReadToEnd() -replace "[\r\n]+", " "
  if ($payload.Length -gt 3000) { $payload = $payload.Substring(0, 3000) }
  $line = @{ ts = (Get-Date).ToUniversalTime().ToString("o"); event = $Event; payload = $payload } | ConvertTo-Json -Compress
  Add-Content -Path (Join-Path $dir "hook-recorder.local.jsonl") -Value $line -Encoding UTF8
} catch { }
exit 0
