# Native build for Windows x64. No installation or browser registration.
[CmdletBinding()]
param([switch] $SkipTests)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Dieses Skript ist fuer Windows bestimmt.' }

function Invoke-FederfuchsDotNet {
    param([string[]] $Arguments)
    & dotnet @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet $($Arguments[0]) fehlgeschlagen (Exitcode $LASTEXITCODE)."
    }
}

Push-Location -LiteralPath $PSScriptRoot
$stage = $null
try {
    $version = & dotnet --version
    if ($LASTEXITCODE -ne 0 -or "$version" -notmatch '^10\.') {
        throw 'Bitte das .NET 10 SDK fuer Windows x64 auswaehlen.'
    }
    if (-not $SkipTests) {
        Invoke-FederfuchsDotNet -Arguments @('run', '--project', 'Federfuchs.Core.Tests\Federfuchs.Core.Tests.csproj', '-c', 'Release')
        Invoke-FederfuchsDotNet -Arguments @('run', '--project', 'BrowserExtension\tests\BridgeTest.csproj', '-c', 'Release')
    }

    $name = 'Federfuchs-win-x64'
    $artifacts = Join-Path $PSScriptRoot 'artifacts'
    $stage = Join-Path $artifacts ('.publish-' + [Guid]::NewGuid().ToString('N'))
    $package = Join-Path $stage $name
    $browser = Join-Path $package 'BrowserExtension'
    $hostDir = Join-Path $browser 'Host'
    $archive = Join-Path $stage "$name.zip"
    [void][IO.Directory]::CreateDirectory($package)

    $release = @('-c', 'Release', '-r', 'win-x64', '--self-contained', 'true',
                 '-p:PublishSingleFile=false', '-p:PublishTrimmed=false', '-p:DebugType=None')
    Invoke-FederfuchsDotNet -Arguments (@('publish', 'Federfuchs\Federfuchs.csproj',
        '-p:Platform=x64', '-p:WindowsAppSDKSelfContained=true', '-o', $package) + $release)
    Invoke-FederfuchsDotNet -Arguments (@('publish', 'Federfuchs.BrowserHost\Federfuchs.BrowserHost.csproj',
        '-o', $hostDir) + $release)

    Copy-Item -LiteralPath 'README.md','BAWA-LICENSE.txt' -Destination $package
    Copy-Item -LiteralPath 'BrowserExtension\addon' -Destination $browser -Recurse
    Copy-Item -LiteralPath 'BrowserExtension\Register.ps1','BrowserExtension\README.md' -Destination $browser

    foreach ($relative in @('Federfuchs.exe', 'Federfuchs.dll', 'coreclr.dll',
                            'Assets\Art\Studio.ffart', 'BrowserExtension\addon\manifest.json',
                            'BrowserExtension\Host\Federfuchs.BrowserHost.exe',
                            'BrowserExtension\Host\coreclr.dll')) {
        if (-not (Test-Path -LiteralPath (Join-Path $package $relative) -PathType Leaf)) {
            throw "Datei im Paket fehlt: $relative"
        }
    }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::CreateFromDirectory(
        $package, $archive, [IO.Compression.CompressionLevel]::Optimal, $true)

    # Replace only the generated release, after the new package is complete.
    $destination = Join-Path $artifacts $name
    $zip = Join-Path $artifacts "$name.zip"
    if (Test-Path -LiteralPath $destination) {
        if (-not (Test-Path -LiteralPath (Join-Path $destination 'Federfuchs.exe') -PathType Leaf)) {
            throw "Ausgabeordner enthaelt keine Federfuchs-Version: $destination"
        }
        Remove-Item -LiteralPath $destination -Recurse -Force
    }
    Move-Item -LiteralPath $package -Destination $destination
    Move-Item -LiteralPath $archive -Destination $zip -Force
    Write-Host "App: $destination\Federfuchs.exe"
    Write-Host "ZIP: $zip"
}
finally {
    if ($stage -and (Test-Path -LiteralPath $stage)) {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
    Pop-Location
}
