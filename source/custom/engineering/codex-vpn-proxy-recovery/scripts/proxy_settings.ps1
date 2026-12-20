# Keep the settings store and listener provider explicit for offline tests.
function Set-VerifiedProxySettings {
    param(
        [type]$Settings,
        [string]$Proxy,
        [string[]]$ProxyNames,
        [int]$InitialPid,
        [int]$ExpectedListenerPid,
        [scriptblock]$ReadPid
    )
    $noProxy = $Settings::GetEnvironmentVariable('NO_PROXY', 'User')
    if (-not $noProxy -and $Settings::GetEnvironmentVariable('NO_PROXY', 'Machine')) {
        throw 'Machine bypass settings present. Review the effective bypass list before creating a user override.'
    }
    $entries = @()
    if ($noProxy) {
        $entries = @($noProxy -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    }
    foreach ($localEntry in @('localhost', '127.0.0.1', '::1')) {
        if ($entries -notcontains $localEntry) {
            $entries += $localEntry
        }
    }
    $changes = [ordered]@{}
    foreach ($name in $proxyNames) { $changes[$name] = $proxy }
    $changes['NO_PROXY'] = $entries -join ','
    $previous = @{}
    foreach ($name in $changes.Keys) {
        $previous[$name] = $Settings::GetEnvironmentVariable($name, 'User')
    }
    if ($ExpectedListenerPid -le 0 -or $InitialPid -ne $ExpectedListenerPid -or
        (& $ReadPid) -ne $ExpectedListenerPid) {
        throw 'Preview first and provide the verified -ExpectedListenerPid. Listener missing or changed.'
    }

    $written = @()
    try {
        foreach ($name in $changes.Keys) {
            $Settings::SetEnvironmentVariable($name, $changes[$name], 'User')
            $written += $name
        }
    } catch {
        $failedName = $name
        foreach ($key in $written) {
            try {
                $Settings::SetEnvironmentVariable($key, $previous[$key], 'User')
            } catch {
                Write-Warning "Could not restore $key. Review its user setting."
            }
        }
        throw "Could not save $failedName. Attempted to restore earlier changes."
    }
}
