[CmdletBinding()]
param([switch]$LibraryOnly)

function Test-TailIPv4 {
    param([string]$Value)
    if ($Value -notmatch '^100\.([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})$') { return $false }
    $middle = [int]$Matches[1]
    return ($middle -ge 64 -and $middle -le 127 -and
        [int]$Matches[2] -le 255 -and [int]$Matches[3] -le 255)
}

function Get-StatusCode {
    param([string]$BackendState, [string]$Address, [bool]$LocalWeb)
    if ($BackendState -ne 'Running') { return 'TAILSCALE_NOT_RUNNING' }
    if (-not (Test-TailIPv4 $Address)) { return 'TAILSCALE_NO_IPV4' }
    if (-not $LocalWeb) { return 'SUNSHINE_LOCAL_WEB_UNREACHABLE' }
    return 'LOCAL_CHECKS_OK'
}

function Test-LocalWebPort {
    foreach ($hostIp in @('127.0.0.1', '::1')) {
        $client = $null
        $pending = $null
        $waitHandle = $null
        try {
            $ip = [System.Net.IPAddress]::Parse($hostIp)
            $client = [System.Net.Sockets.TcpClient]::new($ip.AddressFamily)
            $pending = $client.BeginConnect($ip, 47990, $null, $null)
            $waitHandle = $pending.AsyncWaitHandle
            if ($waitHandle.WaitOne(1200)) {
                $client.EndConnect($pending)
                if ($client.Connected) { return $true }
            }
        } catch {
            # Closed/unavailable localhost port. Try the next loopback address.
        } finally {
            if ($client) { $client.Dispose() }
            if ($waitHandle) { $waitHandle.Dispose() }
        }
    }
    return $false
}

if ($LibraryOnly) { return }

$tool = $null
if ($env:ProgramFiles) {
    $installed = Join-Path $env:ProgramFiles 'Tailscale\tailscale.exe'
    if (Test-Path -LiteralPath $installed -PathType Leaf) { $tool = $installed }
}
if (-not $tool) {
    $found = Get-Command tailscale.exe -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($found) { $tool = $found.Source }
}
if (-not $tool) {
    Write-Host '[TAILSCALE_NOT_FOUND] Install Tailscale first, or reopen this window.'
    exit 2
}

try {
    $raw = & $tool status --json 2>$null
    $code = $LASTEXITCODE
    $state = ($raw -join "`n") | ConvertFrom-Json -ErrorAction Stop
    if (-not $state.BackendState) { throw 'No backend state' }
    if ($code -ne 0 -and $state.BackendState -eq 'Running') { throw 'Status query failed' }
} catch {
    Write-Host '[TAILSCALE_STATUS_UNAVAILABLE] Open Tailscale from the Start menu and check its status.'
    exit 2
}

$ip4 = @($state.TailscaleIPs | Where-Object { Test-TailIPv4 $_ } | Select-Object -First 1)
$address = if ($ip4.Count) { [string]$ip4[0] } else { '' }
$port = Test-LocalWebPort
$check = Get-StatusCode $state.BackendState $address $port
if ($address) { Write-Host "Host address for Moonlight: $address (keep it private)" }
Write-Host "TCP localhost:47990 listening: $port"
switch ($check) {
    'TAILSCALE_NOT_RUNNING' {
        Write-Host "[$check] Open Tailscale and sign in or reconnect."
        exit 2
    }
    'TAILSCALE_NO_IPV4' {
        Write-Host "[$check] Check Tailscale status before adding this PC."
        exit 2
    }
    'SUNSHINE_LOCAL_WEB_UNREACHABLE' {
        Write-Host "[$check] Check Sunshine is started and is using the default Web UI port."
        exit 2
    }
    'LOCAL_CHECKS_OK' {
        Write-Host "[$check] These checks do not prove Sunshine identity, pairing, UDP, or remote access."
        Write-Host 'On your client: connect to the same tailnet, pair, and try Desktop from another network.'
        exit 0
    }
}
