# Offline test. Only the in-memory store is passed to the write path.
$ErrorActionPreference = 'Stop'
$helpers = Join-Path $PSScriptRoot '../source/custom/engineering/codex-vpn-proxy-recovery/scripts'
. (Join-Path $helpers 'proxy_settings.ps1')

class TestSettings {
    static [hashtable] $values = @{ HTTP_PROXY = 'previous' }
    static [string] $machine = ''
    static [string] $failKey = ''
    static [int] $writes = 0
    static [object] GetEnvironmentVariable($name, $scope) {
        if ($scope -eq 'Machine') { return [TestSettings]::machine }
        return [TestSettings]::values[$name]
    }
    static [void] SetEnvironmentVariable($name, $value, $scope) {
        if ($name -eq [TestSettings]::failKey) { throw 'mock failure' }
        [TestSettings]::writes++
        [TestSettings]::values[$name] = $value
    }
}

function Get-NetTCPConnection {
    [pscustomobject]@{ LocalAddress = '127.0.0.1'; OwningProcess = 42 }
}
$preview = Join-Path $helpers 'repair_codex_proxy.ps1'
& $preview
& $preview -Apply -WhatIf

$params = @{
    Settings = [TestSettings]
    Proxy = 'loopback'
    ProxyNames = @('HTTP_PROXY', 'HTTPS_PROXY', 'WS_PROXY', 'WSS_PROXY')
    InitialPid = 42
    ExpectedListenerPid = 42
    ReadPid = { 43 }
}
function Assert-Rejected($pattern) {
    try { Set-VerifiedProxySettings @params }
    catch { if ($_.Exception.Message -like $pattern) { return }; throw }
    throw 'expected rejection'
}
Assert-Rejected 'Preview first*'
$params.ReadPid = { 42 }
[TestSettings]::machine = 'bypass'
Assert-Rejected 'Machine bypass*'
[TestSettings]::machine = ''
if ([TestSettings]::writes -ne 0) { throw 'unexpected write' }
[TestSettings]::failKey = 'WS_PROXY'
Assert-Rejected 'Could not save WS_PROXY*'
if ([TestSettings]::values.HTTP_PROXY -ne 'previous' -or
    [TestSettings]::values.HTTPS_PROXY -or [TestSettings]::writes -ne 4) { throw 'rollback' }
[TestSettings]::failKey = ''
[TestSettings]::values.NO_PROXY = 'intranet'
Set-VerifiedProxySettings @params
if ([TestSettings]::values.WSS_PROXY -ne 'loopback' -or
    [TestSettings]::values.ALL_PROXY -or
    [TestSettings]::values.NO_PROXY -ne 'intranet,localhost,127.0.0.1,::1') { throw 'apply' }
Write-Output 'Offline proxy checks passed'
