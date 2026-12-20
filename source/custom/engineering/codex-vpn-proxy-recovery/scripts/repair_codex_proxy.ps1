[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('127.0.0.1')]
    [string]$ProxyHost = '127.0.0.1',
    [ValidateRange(1,65535)]
    [int]$ProxyPort = 10808,
    [int]$ExpectedListenerPid,
    [switch]$Apply,
    [switch]$SetAllProxy
)

$ErrorActionPreference = 'Stop'
function Get-VerifiedListener {
    Get-NetTCPConnection -State Listen -LocalPort $ProxyPort -ErrorAction SilentlyContinue |
        Where-Object { $_.LocalAddress -eq $ProxyHost } | Select-Object -First 1
}
$listener = Get-VerifiedListener
if (-not $listener) {
    throw "No matching loopback listener. Confirm the active HTTP/mixed port."
}

$proxy = "http://${ProxyHost}:$ProxyPort"
$proxyNames = @('HTTP_PROXY', 'HTTPS_PROXY', 'WS_PROXY', 'WSS_PROXY')
if ($SetAllProxy) { $proxyNames += 'ALL_PROXY' }
Write-Output "Listener PID: $($listener.OwningProcess). Verify the proxy provider and protocol before applying."
Write-Output "Proposed user settings: $($proxyNames -join ', ') -> $proxy and local bypass entries."
if (-not $Apply -or -not $PSCmdlet.ShouldProcess('User proxy environment', 'Persist settings')) {
    return
}

. (Join-Path $PSScriptRoot 'proxy_settings.ps1')
Set-VerifiedProxySettings -Settings ([Environment]) -Proxy $proxy -ProxyNames $proxyNames `
    -InitialPid $listener.OwningProcess -ExpectedListenerPid $ExpectedListenerPid `
    -ReadPid { (Get-VerifiedListener).OwningProcess }
Write-Output 'User settings saved. Running processes were not restarted.'
