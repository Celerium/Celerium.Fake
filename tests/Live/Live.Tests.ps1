<#
.SYNOPSIS
    Optional integration tests against the real Faker API

.DESCRIPTION
    Pester tests that make real GET requests against the Faker API (https://fakerapi.it/api/v2)

    These tests are tagged with 'Live' and are excluded by default so that the unit tests never depend
    on the availability of the Faker API. The Faker API does not use authentication

    The tests make about 9 requests, the Faker API allows 60 requests per minute

    The FAKE_BASE_URI environment variable can be used to test a self hosted Faker API instance

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    ./build/Invoke-PesterTests.ps1 -Version 1.0.0 -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Live.Tests.ps1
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

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live Faker API requests of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') {

    Context "Resources" {

        It "Get-FakePerson returns the requested number of persons with the requested locale & gender" {
            $Response = Get-FakePerson -Quantity 2 -Locale 'fr_FR' -Gender 'female' -Raw
            $Response.status | Should -Be 'OK'
            $Response.locale | Should -Be 'fr_FR'
            @($Response.data).Count | Should -Be 2
            @($Response.data.gender | Select-Object -Unique) | Should -Be @('female')
            $Response.data[0].firstname | Should -Not -BeNullOrEmpty
        }

        It "Get-FakeCreditCard uses the v2 /creditCards resource" {
            $Card = Get-FakeCreditCard -Quantity 1
            $Card.number | Should -Not -BeNullOrEmpty
            $Card.PSObject.Properties.Name | Should -Contain 'expiration'
        }

        It "Get-FakeProduct honors the product parameters" {
            $Product = Get-FakeProduct -Quantity 1 -Taxes 10 -CategoriesType 'uuid' -CategoriesNumber 2
            $Product.taxes | Should -Be 10
            @($Product.categories).Count | Should -Be 2
            $Product.categories[0] | Should -Match '^[0-9a-f]{8}-'
        }

        It "Get-FakeProduct generates products without tax with -Taxes 0" {
            $Product = Get-FakeProduct -Quantity 1 -Taxes 0
            $Product.taxes | Should -Be 0
            $Product.price | Should -Be $Product.net_price
        }

        It "Get-FakeImage honors the image size" {
            (Get-FakeImage -Quantity 1 -ImageType 'any' -Width 300 -Height 200).url | Should -Match '/300/200'
        }

        It "Get-FakeCustomData returns only the requested fields in order" {
            $Record = Get-FakeCustomData -Field ([ordered]@{ name = 'firstName'; surname = 'lastName'; birthday = 'date' }) -Quantity 1
            @($Record.PSObject.Properties.Name) | Should -Be @('name', 'surname', 'birthday')
            $Record.birthday | Should -Match '^\d{4}-\d{2}-\d{2}$'
        }

        It "Returns the same records for the same seed" {
            $First  = Get-FakePlace -Quantity 2 -Seed 12345
            $Second = Get-FakePlace -Quantity 2 -Seed 12345
            ($First | ConvertTo-Json -Compress) | Should -Be ($Second | ConvertTo-Json -Compress)
        }

    }

}
