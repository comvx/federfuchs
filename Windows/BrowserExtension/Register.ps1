# Run as the current, non-elevated user. The browser checks the exact
# extension origin against the manifest before launching the host.
[CmdletBinding(SupportsShouldProcess = $true, DefaultParameterSetName = 'Install')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'Install')]
    [string] $HostPath,
    [Parameter(ParameterSetName = 'Install')]
    [ValidatePattern('^(?-i:[a-p]{32})$')]
    [string[]] $ChromeId,
    [Parameter(ParameterSetName = 'Install')]
    [ValidatePattern('^(?-i:[a-p]{32})$')]
    [string[]] $EdgeId,
    [Parameter(Mandatory = $true, ParameterSetName = 'Remove')]
    [switch] $Remove
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Dieses Skript ist nur fuer Windows bestimmt.' }
$name = 'com.federfuchs.youtube'
$directory = Join-Path $env:LOCALAPPDATA 'Federfuchs\NativeMessaging'
if (-not $Remove) {
    if (-not ($ChromeId -or $EdgeId)) { throw 'Bitte -ChromeId oder -EdgeId angeben.' }
    $file = Get-Item -LiteralPath $HostPath
    if ($file.PSIsContainer -or $file.Name -ne 'Federfuchs.BrowserHost.exe' -or $file.FullName.StartsWith('\\')) {
        throw 'Bitte die lokale Federfuchs.BrowserHost.exe angeben.'
    }
}
$targets = @(
    @{ Browser='Chrome'; Ids=$ChromeId; Key="Software\Google\Chrome\NativeMessagingHosts\$name" },
    @{ Browser='Edge'; Ids=$EdgeId; Key="Software\Microsoft\Edge\NativeMessagingHosts\$name" }
)
foreach ($target in $targets) {
    if (-not $Remove -and -not $target.Ids) { continue }
    $manifest = Join-Path $directory ($target.Browser + '.json')
    $current = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($target.Key)
    $old = $null
    if ($null -ne $current) {
        try { $old = $current.GetValue('') } finally { $current.Dispose() }
    }
    if ($old -and $old -ne $manifest) {
        throw "Fremder Eintrag HKCU\$($target.Key). Keine Aenderung an diesem Eintrag."
    }
    if ($Remove) {
        if ($PSCmdlet.ShouldProcess("HKCU\$($target.Key) und $manifest", 'Registrierung entfernen')) {
            if ($old -eq $manifest) {
                $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($target.Key, $true)
                try { $key.DeleteValue('', $false) } finally { $key.Dispose() }
            }
            if (Test-Path -LiteralPath $manifest) { Remove-Item -LiteralPath $manifest }
        }
        continue
    }
    if ($PSCmdlet.ShouldProcess("HKCU\$($target.Key) und $manifest", 'Lokalen Host registrieren')) {
        [void][IO.Directory]::CreateDirectory($directory)
        $origins = @($target.Ids | ForEach-Object { "chrome-extension://$_/" })
        $json = [ordered]@{
            name = $name
            description = 'Federfuchs YouTube-Pause'
            path = $file.FullName
            type = 'stdio'
            allowed_origins = $origins
        } | ConvertTo-Json
        [IO.File]::WriteAllText($manifest, $json, [Text.UTF8Encoding]::new($false))
        $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($target.Key)
        try { $key.SetValue('', $manifest, [Microsoft.Win32.RegistryValueKind]::String) }
        finally { $key.Dispose() }
        Write-Host "$($target.Browser) registriert. In Federfuchs aktivieren und das Erweiterungssymbol anklicken."
    }
}
