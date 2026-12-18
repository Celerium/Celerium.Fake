<#
.SYNOPSIS
    Pester tests for the Get-FakeUriParameter function

.DESCRIPTION
    Pester tests for the Get-FakeUriParameter function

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

    NAME: Get-FakeUriParameter.Tests.ps1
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
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] parameter mapping" {

        It "Converts [ <PowerShellName> ] to the Faker API name [ <ApiName> ]" -ForEach @(
            @{ PowerShellName = 'Quantity';         ApiName = '_quantity' }
            @{ PowerShellName = 'Locale';           ApiName = '_locale' }
            @{ PowerShellName = 'Seed';             ApiName = '_seed' }
            @{ PowerShellName = 'Gender';           ApiName = '_gender' }
            @{ PowerShellName = 'Height';           ApiName = '_height' }
            @{ PowerShellName = 'Taxes';            ApiName = '_taxes' }
            @{ PowerShellName = 'CategoriesType';   ApiName = '_categories_type' }
            @{ PowerShellName = 'CategoriesNumber'; ApiName = '_categories_number' }
            @{ PowerShellName = 'Characters';       ApiName = '_characters' }
            @{ PowerShellName = 'BirthdayStart';    ApiName = '_birthday_start' }
            @{ PowerShellName = 'CountryCode';      ApiName = '_country_code' }
            @{ PowerShellName = 'PriceMin';         ApiName = '_price_min' }
        ) {
            $Result = Get-FakeUriParameter -BoundParameter @{ $PowerShellName = 'value' }
            @($Result.Keys) | Should -Be @($ApiName)
            $Result[$ApiName] | Should -Be 'value'
        }

        It "Uses the name map before the default conversion" {
            $Result = Get-FakeUriParameter -BoundParameter @{ ImageType = 'pokemon' } -NameMap @{ ImageType = '_type' }
            $Result['_type'] | Should -Be 'pokemon'
            $Result.Contains('_image_type') | Should -BeFalse
        }

        It "Removes common parameters, the Raw parameter, & excluded parameters" {
            $Bound = @{ Quantity = 5; Raw = [switch]$true; Verbose = [switch]$true; ErrorAction = 'Stop'; Field = @{ a = 'b' } }
            $Result = Get-FakeUriParameter -BoundParameter $Bound -Exclude 'Field'
            @($Result.Keys) | Should -Be @('_quantity')
        }

        It "Returns an ordered dictionary sorted by the Faker API name" {
            $Result = Get-FakeUriParameter -BoundParameter @{ Seed = 1; Quantity = 5; Locale = 'fr_FR'; Gender = 'male' }
            $Result | Should -BeOfType [System.Collections.Specialized.OrderedDictionary]
            @($Result.Keys) | Should -Be @('_gender', '_locale', '_quantity', '_seed')
        }

        It "Returns an empty dictionary when nothing is bound" {
            (Get-FakeUriParameter -BoundParameter @{}).Count | Should -Be 0
        }

    }

}
