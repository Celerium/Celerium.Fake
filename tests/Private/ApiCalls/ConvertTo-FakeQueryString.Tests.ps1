<#
.SYNOPSIS
    Pester tests for the ConvertTo-FakeQueryString function

.DESCRIPTION
    Pester tests for the ConvertTo-FakeQueryString function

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

    NAME: ConvertTo-FakeQueryString.Tests.ps1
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

    Context "[ $CommandName ] conversion" {

        It "Returns an empty string for <Name>" -ForEach @(
            @{ Name = 'no filter';       Filter = $null }
            @{ Name = 'an empty filter'; Filter = @{} }
        ) {
            ConvertTo-FakeQueryString -UriFilter $Filter | Should -BeExactly ''
        }

        It "Keeps the order of an ordered dictionary & the leading underscore of Faker API parameters" {
            ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_quantity' = 5; '_locale' = 'fr_FR'; 'name' = 'firstName' }) |
                Should -BeExactly '_quantity=5&_locale=fr_FR&name=firstName'
        }

        It "Skips null values" {
            ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_quantity' = 5; '_locale' = $null }) | Should -BeExactly '_quantity=5'
        }

        It "Url encodes names & values" {
            $Filter = [ordered]@{ ('caf' + [char]0x00E9) = 'city'; 'a&b' = 'x=y z'; 'n' = 'a/b?c#d' }
            ConvertTo-FakeQueryString -UriFilter $Filter | Should -BeExactly 'caf%C3%A9=city&a%26b=x%3Dy%20z&n=a%2Fb%3Fc%23d'
        }

        It "Sends booleans as lowercase true\false" {
            ConvertTo-FakeQueryString -UriFilter ([ordered]@{ a = $true; b = $false }) | Should -BeExactly 'a=true&b=false'
        }

        It "Formats dates as yyyy-MM-dd" {
            ConvertTo-FakeQueryString -UriFilter @{ '_birthday_start' = [datetime]::new(2000, 1, 31, 23, 59, 59) } | Should -BeExactly '_birthday_start=2000-01-31'
        }

        It "Formats numbers with the invariant culture" {
            $Culture = [System.Threading.Thread]::CurrentThread.CurrentCulture
            try {
                [System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::GetCultureInfo('de-DE')
                ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_price_min' = [double]10.35; '_price_max' = [double]10320.99 }) |
                    Should -BeExactly '_price_min=10.35&_price_max=10320.99'
            }
            finally { [System.Threading.Thread]::CurrentThread.CurrentCulture = $Culture }
        }

        It "Throws for a value that is not a single value [ <Name> ]" -ForEach @(
            @{ Name = 'array';     Value = @(1, 2) }
            @{ Name = 'hashtable'; Value = @{ a = 1 } }
        ) {
            { ConvertTo-FakeQueryString -UriFilter @{ '_quantity' = $Value } } | Should -Throw '*_quantity*not supported*'
        }

        It "Throws for an empty parameter name" {
            { ConvertTo-FakeQueryString -UriFilter @{ ' ' = 'x' } } | Should -Throw '*cannot be empty*'
        }

    }

}
