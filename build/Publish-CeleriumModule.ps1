<#
.SYNOPSIS
    Creates the release ZIP archive or the NuGet package of a built module & publishes the package to the PowerShell Gallery

.DESCRIPTION
    The Publish-CeleriumModule script creates the release files of a module that was built with
    Invoke-ModuleBuild.ps1 (build\<ModuleName>\<Version>)

        -Target Zip     - Creates build\Release\<ModuleName>-<Version>.zip for offline installations
                          The archive contains a <ModuleName> folder with the module manifest, the .psm1 file, & the Resources folder
        -Target Package - Creates build\Release\<ModuleName>.<Version>.nupkg with Compress-PSResource & publishes it
                          to the PowerShell Gallery (PSGallery) with Publish-PSResource, unless -SkipPublish is used

    The PowerShell Gallery API key is read from the PSGALLERY_API_KEY environment variable, it is never
    written to a file or to the output. A version that is already published is not published again

    Microsoft.PowerShell.PSResourceGet 1.1.0 or newer is required for the Package target, run
    build\Install-Prerequisites.ps1 to install it

    The GitHub release notes & CHANGELOG.md are generated automatically by the Release & Changelog workflows

    Always run this script with its path (./build/Publish-CeleriumModule.ps1), PowerShellGet
    has a command with a similar name

.PARAMETER ModuleName
    The name of the module to publish

    Default value: Celerium.Fake

.PARAMETER Version
    The build version to publish

    Default value: the ModuleVersion of the source module manifest

.PARAMETER Target
    The release file to create

    Default value: Zip

    Allowed values:
        'Zip', 'Package'

.PARAMETER Repository
    The PSResourceGet repository the package is published to

    Default value: PSGallery

.PARAMETER SkipPublish
    Creates the NuGet package without publishing it, used for dry runs

.EXAMPLE
    ./build/Publish-CeleriumModule.ps1

    Creates the build\Release\Celerium.Fake-<Version>.zip archive

.EXAMPLE
    ./build/Publish-CeleriumModule.ps1 -Target Package -SkipPublish

    Creates the build\Release\Celerium.Fake.<Version>.nupkg package without publishing it

.EXAMPLE
    $env:PSGALLERY_API_KEY = '<api key from a secret store>'
    ./build/Publish-CeleriumModule.ps1 -Target Package -Version 1.0.0

    Creates the NuGet package & publishes it to the PowerShell Gallery

.INPUTS
    N/A

.OUTPUTS
    System.IO.FileInfo

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Publish-CeleriumModule.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-09-11
        EMAIL:   celerium@celerium.org
        Updated: 2026-12-18

    TODO:

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Fake',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [ValidatePattern('^\d+\.\d+\.\d+(\.\d+)?$')]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [ValidateSet('Zip', 'Package')]
    [string]$Target = 'Zip',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$Repository = 'PSGallery',

    [Parameter(Mandatory = $false)]
    [switch]$SkipPublish
)

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

try {

    $RootPath       = Split-Path -Path $PSScriptRoot -Parent
    $BuildPath      = Join-Path -Path $RootPath -ChildPath 'build'
    $ReleasePath    = Join-Path -Path $BuildPath -ChildPath 'Release'

    if (-not $Version) {
        $Version = (Import-PowerShellDataFile -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1")).ModuleVersion
    }

    $ModulePath = Join-Path -Path (Join-Path -Path $BuildPath -ChildPath $ModuleName) -ChildPath $Version
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    if (-not (Test-Path -Path $ModulePsd1 -PathType Leaf)) {
        throw "The built module [ $ModulePsd1 ] was not found, run ./build/Invoke-ModuleBuild.ps1 -Version $Version first"
    }

    $Manifest = Test-ModuleManifest -Path $ModulePsd1 -ErrorAction Stop
    if ($Manifest.Version.ToString() -ne $Version) {
        throw "The built module version [ $($Manifest.Version) ] does not match the requested version [ $Version ]"
    }

    if (-not (Test-Path -Path $ReleasePath)) { New-Item -Path $ReleasePath -ItemType Directory -Force > $null }

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Prerequisites ]

#Region     [ Main Code ]

try {

    switch ($Target) {

        'Zip' {

            $ZipPath = Join-Path -Path $ReleasePath -ChildPath "$ModuleName-$Version.zip"

            if ($PSCmdlet.ShouldProcess($ZipPath, 'Create the release ZIP archive')) {

                # The archive has a single module folder so it can be extracted directly into a PSModulePath folder
                $StagingPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "$ModuleName-zip-$([guid]::NewGuid().ToString('N'))"
                $StagedModule = Join-Path -Path $StagingPath -ChildPath $ModuleName

                try {
                    New-Item -Path $StagedModule -ItemType Directory -Force > $null
                    Copy-Item -Path (Join-Path -Path $ModulePath -ChildPath '*') -Destination $StagedModule -Recurse -Force

                    if (Test-Path -Path $ZipPath) { Remove-Item -Path $ZipPath -Force }

                    Add-Type -AssemblyName System.IO.Compression.FileSystem
                    [System.IO.Compression.ZipFile]::CreateFromDirectory($StagedModule, $ZipPath, [System.IO.Compression.CompressionLevel]::Optimal, $true)
                }
                finally {
                    Remove-Item -Path $StagingPath -Recurse -Force -ErrorAction SilentlyContinue
                }

                Write-Verbose "Created the release archive [ $ZipPath ]"
                Get-Item -Path $ZipPath

            }

        }

        'Package' {

            Import-Module -Name Microsoft.PowerShell.PSResourceGet -MinimumVersion 1.1.0 -ErrorAction Stop -Verbose:$false

            $NupkgPath = Join-Path -Path $ReleasePath -ChildPath "$ModuleName.$Version.nupkg"

            if ($PSCmdlet.ShouldProcess($NupkgPath, 'Create the NuGet package')) {

                if (Test-Path -Path $NupkgPath) { Remove-Item -Path $NupkgPath -Force }

                Compress-PSResource -Path $ModulePath -DestinationPath $ReleasePath -ErrorAction Stop

                if (-not (Test-Path -Path $NupkgPath -PathType Leaf)) {
                    throw "The NuGet package [ $NupkgPath ] was not created"
                }

                Write-Verbose "Created the NuGet package [ $NupkgPath ]"
                Get-Item -Path $NupkgPath

            }

            if ($SkipPublish) {
                Write-Verbose "Skipping publishing [ $ModuleName $Version ] to [ $Repository ]"
                break
            }

            if (-not $env:PSGALLERY_API_KEY) {
                throw "The PSGALLERY_API_KEY environment variable is not set, the package cannot be published to [ $Repository ]"
            }

            $Published = Find-PSResource -Name $ModuleName -Version $Version -Repository $Repository -ErrorAction SilentlyContinue
            if ($Published) {
                Write-Warning "[ $ModuleName $Version ] is already published to [ $Repository ], nothing is published"
                break
            }

            if ($PSCmdlet.ShouldProcess("$ModuleName $Version", "Publish to [ $Repository ]")) {
                Publish-PSResource -NupkgPath $NupkgPath -Repository $Repository -ApiKey $env:PSGALLERY_API_KEY -ErrorAction Stop
                Write-Verbose "Published [ $ModuleName $Version ] to [ $Repository ]"
            }

        }

    }

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Main Code ]
