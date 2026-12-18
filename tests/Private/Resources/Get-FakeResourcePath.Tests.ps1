<#
.SYNOPSIS
    Pester tests for the Get-FakeResourcePath function

.DESCRIPTION
    Pester tests for the Get-FakeResourcePath function

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-FakeResourcePath.Tests.ps1
    Type: PowerShell

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Fake',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $ExpectedPath = Join-Path -Path $ModulePath -ChildPath 'Resources'
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('resources') {

    Context "[ $CommandName ] paths" {

        It "Returns the Resources folder of the imported module" {
            (Get-FakeResourcePath).TrimEnd('\', '/') | Should -Be $ExpectedPath.TrimEnd('\', '/')
        }

        It "Returns the path of a resource file" {
            Get-FakeResourcePath -Name 'FakeApiReference.psd1' | Should -Be (Join-Path -Path $ExpectedPath -ChildPath 'FakeApiReference.psd1')
        }

        It "Throws for a resource that does not exist" {
            { Get-FakeResourcePath -Name 'Missing.psd1' } | Should -Throw '*was not found*'
        }

        It "Rejects the path [ <_> ]" -ForEach '..', '..\Celerium.Fake.psd1', '../Celerium.Fake.psd1', 'C:\Windows' {
            { Get-FakeResourcePath -Name $_ } | Should -Throw
        }

    }

}
