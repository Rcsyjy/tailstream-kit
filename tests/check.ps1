$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'Doctor.ps1') -LibraryOnly
function Assert-Equal {
    param($Expected, $Actual)
    if ($Actual -cne $Expected) { throw "Expected '$Expected', got '$Actual'" }
}
foreach ($candidate in @('100.64.0.1', '100.127.255.255')) { Assert-Equal $true (Test-TailIPv4 $candidate) }
foreach ($candidate in @('', '100.63.0.1', '100.128.0.1', '100.64.256.1', '192.168.1.1', 'fd7a:115c:a1e0::1')) {
    Assert-Equal $false (Test-TailIPv4 $candidate)
}
Assert-Equal 'TAILSCALE_NOT_RUNNING' (Get-StatusCode 'NeedsLogin' '' $false)
Assert-Equal 'TAILSCALE_NO_IPV4' (Get-StatusCode 'Running' '' $false)
Assert-Equal 'SUNSHINE_LOCAL_WEB_UNREACHABLE' (Get-StatusCode 'Running' '100.64.0.1' $false)
Assert-Equal 'LOCAL_CHECKS_OK' (Get-StatusCode 'Running' '100.64.0.1' $true)
Write-Host '12 assertions passed. No installation or connection was attempted.'
