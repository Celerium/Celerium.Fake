<#
.SYNOPSIS
    Builds & prepares a PowerShell module for deployment

.DESCRIPTION
    The Invoke-ModuleBuild.ps1 script builds & prepares a PowerShell
    module for deployment

    The built module (build\<ModuleName>\<Version>) only contains the module manifest, a single
    .psm1 file with every private & public function, & the Resources folder

    An existing build of the same version is replaced

.PARAMETER ModuleName
    The name of the module to build

    Example: Celerium.Fake

.PARAMETER Version
    The module version (a version such as 1.2.3, the version is also used as the name of the output folder)

.PARAMETER UnversionedOutputDirectory
    Overrides the VersionedOutputDirectory, producing an OutputDirectory without a version number as the last folder

.EXAMPLE
    .\Invoke-ModuleBuild.ps1 -Version 1.2.3

    Compiles the module files located in ..\moduleName and builds
    a combined module in ...\build\moduleName\1.2.3

.INPUTS
    N/A

.OUTPUTS
    N/A

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ModuleBuild.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2026-12-18

    TODO:

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1
#Requires -Modules @{ ModuleName="ModuleBuilder";   ModuleVersion="3.2.18" }

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.Fake',

        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [ValidatePattern('^\d+\.\d+\.\d+(\.\d+)?$')]
        [string]$Version,

        [Parameter(Mandatory=$false)]
        [switch]$UnversionedOutputDirectory
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm) - [ $($PSCmdlet.ParameterSetName) ]"
Write-Verbose ''

#Region     [ Prerequisites ]

$StartDate = Get-Date

#EndRegion  [ Prerequisites ]

#Region     [ Build Module ]

try {

    $RootPath = Split-Path -Path $PSScriptRoot -Parent

    $ModulePath         = Join-Path -Path $RootPath -ChildPath $ModuleName
    $SourcePath         = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
    $OutputDirectory    = Join-Path -Path $RootPath -ChildPath "build"

    $BuiltModulePath    = if ($UnversionedOutputDirectory) { Join-Path -Path $OutputDirectory -ChildPath $ModuleName }
                          else { Join-Path -Path (Join-Path -Path $OutputDirectory -ChildPath $ModuleName) -ChildPath $Version }

    # Files of a previous build of the same version are removed so that only the current files are part of the build
    if ((Test-Path -Path $BuiltModulePath) -and $PSCmdlet.ShouldProcess($BuiltModulePath, 'Remove the previous build')) {
        Remove-Item -Path $BuiltModulePath -Recurse -Force
    }

    $Params = @{
        SourcePath      = $SourcePath
        OutputDirectory = $OutputDirectory
        Version         = $Version
        PublicFilter    = Join-Path -Path 'Private','Public' -ChildPath "*.ps1"
        CopyPaths       = @('Resources')
        UnversionedOutputDirectory = $UnversionedOutputDirectory
    }

    Build-Module @Params -Verbose

    #Replace & comment out NestedModules from nonBuilt module
    $ModulePathBuilt = Join-Path -Path $BuiltModulePath -ChildPath "$ModuleName.psd1"
    Update-Metadata -Path $ModulePathBuilt -PropertyName NestedModules -Value  @()
    (Get-Content -Path $ModulePathBuilt -Raw) -replace 'NestedModules = @\(\)', '# NestedModules = @()' | Set-Content -Path $ModulePathBuilt

    # ModuleBuilder exports a function for every file name, which includes scripts that are not functions such as
    # Initialize-FakeModuleSettings.ps1, so the built module exports the same functions as the source manifest
    $SourceManifest = Import-PowerShellDataFile -Path $SourcePath
    Update-Metadata -Path $ModulePathBuilt -PropertyName FunctionsToExport -Value @($SourceManifest.FunctionsToExport)

    $BuiltItems = @(Get-ChildItem -Path $BuiltModulePath -Force | Select-Object -ExpandProperty Name | Sort-Object)
    $Expected   = @("$ModuleName.psd1", "$ModuleName.psm1", 'Resources' | Sort-Object)
    if (Compare-Object -ReferenceObject $Expected -DifferenceObject $BuiltItems) {
        throw "The built module [ $BuiltModulePath ] contains [ $($BuiltItems -join ', ') ] instead of only [ $($Expected -join ', ') ]"
    }

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Build Module ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)