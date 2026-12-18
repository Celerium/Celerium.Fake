<#
.SYNOPSIS
    Pester tests for the Add-FakeBaseURI, Get-FakeBaseURI, & Remove-FakeBaseURI functions

.DESCRIPTION
    Pester tests for the Add-FakeBaseURI, Get-FakeBaseURI, & Remove-FakeBaseURI functions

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

    NAME: Add-FakeBaseURI.Tests.ps1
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

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('baseUri') {

    Context "[ $CommandName ] adding the base URI" {

        AfterEach {
            Add-FakeBaseURI
        }

        It "Uses the Faker API v2 base URI by default" {
            Add-FakeBaseURI
            Get-FakeBaseURI | Should -BeExactly 'https://fakerapi.it/api/v2'
        }

        It "Is set to the default base URI when the module is imported" {
            Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
            Get-FakeBaseURI | Should -BeExactly 'https://fakerapi.it/api/v2'
        }

        It "Normalizes [ <Uri> ]" -ForEach @(
            @{ Uri = 'https://faker.example.org/api/v2/';           Expected = 'https://faker.example.org/api/v2' }
            @{ Uri = ' https://faker.example.org/api/v2?x=1 ';      Expected = 'https://faker.example.org/api/v2' }
            @{ Uri = 'https://faker.example.org';                   Expected = 'https://faker.example.org' }
        ) {
            Add-FakeBaseURI -BaseURI $Uri
            Get-FakeBaseURI | Should -BeExactly $Expected
        }

        It "Accepts the base URI from the pipeline & the Set-FakeBaseURI alias" {
            'https://pipeline.example.org/api/v2' | Add-FakeBaseURI
            Get-FakeBaseURI | Should -BeExactly 'https://pipeline.example.org/api/v2'

            Set-FakeBaseURI -BaseURI 'https://alias.example.org/api/v2'
            Get-FakeBaseURI | Should -BeExactly 'https://alias.example.org/api/v2'
        }

        It "Rejects the invalid base URI [ <_> ]" -ForEach 'http://fakerapi.it/api/v2', 'fakerapi.it/api/v2', 'ftp://fakerapi.it' {
            { Add-FakeBaseURI -BaseURI $_ } | Should -Throw '*must be an absolute https url*'
        }

    }

    Context "[ $CommandName ] removing the base URI" {

        AfterEach {
            Add-FakeBaseURI
        }

        It "Removes the base URI & Get-FakeBaseURI warns that it is not set" {
            Remove-FakeBaseURI
            Get-FakeBaseURI -WarningVariable Warnings -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $Warnings | Should -Not -BeNullOrEmpty
        }

        It "Does not remove the base URI with -WhatIf" {
            Remove-FakeBaseURI -WhatIf
            Get-FakeBaseURI | Should -BeExactly 'https://fakerapi.it/api/v2'
        }

        It "Warns when there is nothing to remove" {
            Remove-FakeBaseURI
            Remove-FakeBaseURI -WarningVariable Warnings -WarningAction SilentlyContinue
            $Warnings | Should -Not -BeNullOrEmpty
        }

    }

}
