# Checagem de rede do preflight (somente leitura). Windows, PowerShell 5.1+. Somente ASCII.
# Le harness\local\env.local.yaml (environment.host, network.https_proxy).
# Nao imprime o host nem a URL do ambiente; usa o rotulo <host>.
# Codigos de saida: 0 = ok ou nada a checar, 1 = problema encontrado.
# Mapeia cada achado para a base de problemas: harness\knowledge\INDEX.md

$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$EnvFile = if ($env:HARNESS_ENV_FILE) { $env:HARNESS_ENV_FILE } else { Join-Path $Root 'harness\local\env.local.yaml' }
$Timeout = if ($env:PREFLIGHT_TIMEOUT) { [int]$env:PREFLIGHT_TIMEOUT } else { 20 }
$script:Problems = 0

function Say-Ok($m)   { Write-Host "[ok]    $m" }
function Say-Warn($m) { Write-Host "[aviso] $m" }
function Say-Fail($m) { Write-Host "[falha] $m"; $script:Problems++ }
function Say-Info($m) { Write-Host "        $m" }

# Le um valor simples de "chave: valor" do YAML (remove aspas e comentario).
function Get-Yaml($key) {
    if (-not (Test-Path $EnvFile)) { return '' }
    $line = Select-String -Path $EnvFile -Pattern ("^\s*" + $key + ":") | Select-Object -First 1
    if (-not $line) { return '' }
    $v = $line.Line -replace ("^\s*" + $key + ":\s*"), ''
    $v = $v -replace '\s+#.*$', ''
    $v = $v.Trim().Trim('"').Trim("'")
    return $v
}

function Get-Code($args2) {
    $out = & curl.exe @args2 2>$null
    if ([string]::IsNullOrEmpty($out)) { return '000' }
    return ($out | Out-String).Trim()
}

Write-Host 'Preflight de rede (somente leitura)'

# 0. Fontes oficiais de consulta (independe do ambiente da pessoa).
# Só prova alcance HTTP. Não prova que o conteúdo foi lido: páginas renderizadas por
# JavaScript podem exigir navegador. Se o agente não conseguir ler, deve dizer que não verificou.
foreach ($d in @('docs.pega.com', 'support.pega.com', 'community.pega.com', 'forums.pega.com', 'academy.pega.com')) {
    $code = '000'
    try {
        $r = Invoke-WebRequest -Uri ("https://" + $d + "/") -Method Head -UseBasicParsing -TimeoutSec 20
        $code = [string]$r.StatusCode
    } catch {
        if ($_.Exception.Response) { $code = [string][int]$_.Exception.Response.StatusCode }
    }
    if ($code -match '^[23]') { Say-Ok ("fonte oficial " + $d + ": HTTP " + $code + " (alcance; conteudo nao verificado por esta checagem)") }
    elseif ($code -eq '000') { Say-Warn ("fonte oficial " + $d + ": sem resposta. Consulta nao verificada.") }
    else { Say-Warn ("fonte oficial " + $d + ": HTTP " + $code + ". Consulta nao verificada.") }
}
Say-Info 'Se uma pagina nao trouxer o texto (JavaScript), usar o navegador ou dizer que nao foi verificado.'

if (-not (Test-Path $EnvFile)) {
    Say-Warn 'harness\local\env.local.yaml nao existe: copie harness\local\env.example.yaml e preencha. Checagem de rede pulada.'
    exit 0
}
$HostName = Get-Yaml 'host'
$Proxy = Get-Yaml 'https_proxy'
if (-not $HostName) {
    Say-Warn 'environment.host vazio em env.local.yaml: checagem de alcance pulada (o host e opcional).'
    exit 0
}
if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) {
    Say-Warn 'curl.exe nao encontrado: checagem de alcance pulada.'
    exit 0
}

# 1. Proxy do sistema (Windows): so indica se ha PAC ou proxy; nao imprime a URL.
try {
    $is = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction Stop
    if ($is.AutoConfigURL) { Say-Ok 'o sistema usa PAC (navegador passa pelo proxy; CLIs e Java nao)' }
    elseif ($is.ProxyEnable -eq 1 -and $is.ProxyServer) { Say-Ok 'o sistema usa proxy fixo' }
    else { Say-Ok 'o sistema nao configura proxy' }
} catch { Say-Warn 'nao foi possivel ler o proxy do sistema.' }

# 2. Alcance direto
$direct = Get-Code @('-s', '-o', 'NUL', '-w', '%{http_code}', '--max-time', "$Timeout", "https://$HostName/")
$needProxy = $false
switch -Regex ($direct) {
    '^[23]' { Say-Ok "alcance direto a <host>: HTTP $direct" }
    '^403$' { Say-Warn 'alcance direto a <host>: HTTP 403 (o balanceador do ambiente nao aceita o acesso desta rede)'; $needProxy = $true }
    '^000$' { Say-Fail "sem resposta de <host> em ${Timeout}s (ambiente hibernando, rede bloqueada ou nome incorreto). Ver KI-002 e KI-011." }
    default { Say-Warn "alcance direto a <host>: HTTP $direct" }
}

# 3. Alcance pelo proxy
if ($Proxy) {
    $via = Get-Code @('-s', '-o', 'NUL', '-w', '%{http_code}', '--max-time', "$Timeout", '-x', "http://$Proxy", "https://$HostName/")
    switch -Regex ($via) {
        '^[23]' { Say-Ok "alcance pelo proxy configurado: HTTP $via"; if ($direct -eq '403') { $needProxy = $true } }
        '^000$' { Say-Fail "proxy configurado em env.local.yaml ($Proxy) nao responde. Confira host e porta. Ver KI-001." }
        default { Say-Warn "alcance pelo proxy configurado: HTTP $via" }
    }
} elseif ($needProxy) {
    Say-Fail 'ambiente bloqueado para esta rede (HTTP 403) e network.https_proxy esta vazio. Conecte-se a VPN ou rede corporativa exigida pelo seu ambiente, ou informe o proxy em env.local.yaml. Sem uma dessas, o login nao e possivel. Ver KI-011 e KI-001.'
}

# 4. Emissor do certificado (inspecao TLS) - somente acesso direto
if (-not $Proxy -and $direct -ne '000') {
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $iar = $tcp.BeginConnect($HostName, 443, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne($Timeout * 1000)) {
            $tcp.EndConnect($iar)
            $cb = [System.Net.Security.RemoteCertificateValidationCallback]{ param($a, $b, $c, $d) $true }
            $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, $cb)
            $ssl.AuthenticateAsClient($HostName)
            $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
            $issuer = $cert.Issuer
            Say-Info "emissor do certificado: $issuer"
            if ($issuer -match 'Amazon|DigiCert|Let.s Encrypt|GlobalSign|Sectigo|Pega') {
                Say-Ok 'certificado de CA publica (sem inspecao TLS aparente)'
            } else {
                Say-Warn 'o emissor nao parece CA publica: provavel inspecao TLS; o Java precisara do truststore do sistema (Windows-ROOT, a confirmar). Ver KI-001 e KI-004.'
            }
            $ssl.Dispose()
        }
        $tcp.Close()
    } catch { Say-Info 'nao foi possivel ler o certificado do ambiente.' }
}

# 5. Processos Java do MCP
$procs = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -and $_.CommandLine -like '*infinity-rules-mcp.jar*' })
if ($procs.Count -eq 0) {
    Say-Warn 'nenhum processo infinity-rules-mcp.jar em execucao: faca uma chamada leve ao MCP e repita a checagem.'
} else {
    foreach ($p in $procs) {
        Say-Info ("processo " + $p.ProcessId + " em execucao (o Windows nao expoe o ambiente de outro processo; confira JAVA_TOOL_OPTIONS na configuracao do cliente). Ver KI-004.")
    }
}

Write-Host ''
if ($script:Problems -eq 0) {
    Write-Host 'Resultado: rede sem pendencias bloqueantes.'
    exit 0
}
Write-Host ("Resultado: " + $script:Problems + " pendencia(s). Consulte harness\knowledge\INDEX.md (skill pega-troubleshoot).")
exit 1
