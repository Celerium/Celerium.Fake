<#
.SYNOPSIS
    Pester tests for the Celerium.Fake module settings functions

.DESCRIPTION
    Pester tests for the Export-FakeModuleSettings, Import-FakeModuleSettings,
    Get-FakeModuleSettings, & Remove-FakeModuleSettings functions

    Every configuration file is created in the Pester TestDrive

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

    NAME: Export-FakeModuleSettings.Tests.ps1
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

    $SavedEnvironment = $env:FAKE_BASE_URI
}

AfterAll {
    $env:FAKE_BASE_URI = $SavedEnvironment
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeEach {
        $ConfigPath = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid().ToString('N'))
        $env:FAKE_BASE_URI = $null
        Add-FakeBaseURI
    }

    AfterEach {
        $env:FAKE_BASE_URI = $null
        Add-FakeBaseURI
    }

    Context "[ $CommandName ] exporting & importing" {

        It "Throws when the base URI is not set" {
            Remove-FakeBaseURI
            { Export-FakeModuleSettings -FakeConfigPath $ConfigPath } | Should -Throw '*FakeModuleBaseURI*'
        }

        It "Exports only the base URI & imports it again" {
            Add-FakeBaseURI -BaseURI 'https://faker.example.org/api/v2'
            Export-FakeModuleSettings -FakeConfigPath $ConfigPath

            $Settings = Get-FakeModuleSettings -FakeConfigPath $ConfigPath
            @($Settings.Keys) | Should -Be @('FakeModuleBaseURI')
            $Settings.FakeModuleBaseURI | Should -Be 'https://faker.example.org/api/v2'

            Add-FakeBaseURI
            Import-FakeModuleSettings -FakeConfigPath $ConfigPath
            Get-FakeBaseURI | Should -Be 'https://faker.example.org/api/v2'
        }

        It "Uses a custom configuration file name" {
            Export-FakeModuleSettings -FakeConfigPath $ConfigPath -FakeConfigFile 'Custom.psd1'
            Join-Path -Path $ConfigPath -ChildPath 'Custom.psd1' | Should -Exist
        }

        It "Uses the default base URI when there is no configuration file" {
            Remove-FakeBaseURI
            Import-FakeModuleSettings -FakeConfigPath $ConfigPath
            Get-FakeBaseURI | Should -Be 'https://fakerapi.it/api/v2'
        }

        It "Sets the user agent" {
            Import-FakeModuleSettings -FakeConfigPath $ConfigPath
            Get-Variable -Name 'FakeModuleUserAgent' -Scope Global -ValueOnly | Should -Match '^Celerium\.Fake/\d+\.\d+\.\d+ - '
        }

        It "Uses the FAKE_BASE_URI environment variable before the configuration file" {
            Add-FakeBaseURI -BaseURI 'https://file.example.org/api/v2'
            Export-FakeModuleSettings -FakeConfigPath $ConfigPath

            $env:FAKE_BASE_URI = 'https://environment.example.org/api/v2'
            Import-FakeModuleSettings -FakeConfigPath $ConfigPath
            Get-FakeBaseURI | Should -Be 'https://environment.example.org/api/v2'
        }

        It "Warns & keeps the current base URI when FAKE_BASE_URI is not valid" {
            $env:FAKE_BASE_URI = 'http://insecure.example.org'
            Import-FakeModuleSettings -FakeConfigPath $ConfigPath -WarningVariable Warnings -WarningAction SilentlyContinue
            ($Warnings -join ' ') | Should -Match 'FAKE_BASE_URI'
            Get-FakeBaseURI | Should -Be 'https://fakerapi.it/api/v2'
        }

        It "Warns when the configuration file cannot be loaded" {
            New-Item -Path $ConfigPath -ItemType Directory -Force > $null
            Set-Content -Path (Join-Path -Path $ConfigPath -ChildPath 'config.psd1') -Value 'this is not a data file {'
            Import-FakeModuleSettings -FakeConfigPath $ConfigPath -WarningVariable Warnings -WarningAction SilentlyContinue
            $Warnings | Should -Not -BeNullOrEmpty
            Get-FakeBaseURI | Should -Be 'https://fakerapi.it/api/v2'
        }

    }

    Context "[ $CommandName ] removing" {

        It "Removes the configuration folder" {
            Export-FakeModuleSettings -FakeConfigPath $ConfigPath
            Remove-FakeModuleSettings -FakeConfigPath $ConfigPath > $null
            $ConfigPath | Should -Not -Exist
            Get-FakeBaseURI | Should -Not -BeNullOrEmpty
        }

        It "Removes the base URI variable with -AndVariables" {
            Export-FakeModuleSettings -FakeConfigPath $ConfigPath
            Remove-FakeModuleSettings -FakeConfigPath $ConfigPath -AndVariables > $null
            Get-FakeBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Does not remove anything with -WhatIf" {
            Export-FakeModuleSettings -FakeConfigPath $ConfigPath
            Remove-FakeModuleSettings -FakeConfigPath $ConfigPath -AndVariables -WhatIf
            $ConfigPath | Should -Exist
            Get-FakeBaseURI | Should -Not -BeNullOrEmpty
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-FakeBaseURI -ModuleName $ModuleName { }

            Remove-FakeModuleSettings -FakeConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-FakeBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-FakeBaseURI -ModuleName $ModuleName { }

            Remove-FakeModuleSettings -FakeConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-FakeBaseURI -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Warns when there is no configuration folder" {
            Remove-FakeModuleSettings -FakeConfigPath $ConfigPath -WarningVariable Warnings -WarningAction SilentlyContinue
            $Warnings | Should -Not -BeNullOrEmpty
        }

    }

}
