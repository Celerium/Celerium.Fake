<#
.SYNOPSIS
    Pester tests for the Write-FakeLog function

.DESCRIPTION
    Pester tests for the Write-FakeLog function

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

    NAME: Write-FakeLog.Tests.ps1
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

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('logging') {

    Context "[ $CommandName ] output" {

        It "Writes a prefixed message to the verbose stream" {
            $Output = Write-FakeLog -FunctionName 'Get-FakePerson' -Message 'Generated [ 10 ] records' -Verbose 4>&1
            "$Output" | Should -BeExactly '[ Get-FakePerson ] - Generated [ 10 ] records'
        }

        It "Indents a message" {
            $Output = Write-FakeLog -FunctionName 'Get-FakePerson' -Message 'Detail' -Indent -Verbose 4>&1
            "$Output" | Should -BeExactly '[ Get-FakePerson ] -     Detail'
        }

        It "Writes a message without a prefix" {
            "$(Write-FakeLog -Message 'Plain' -Verbose 4>&1)" | Should -BeExactly 'Plain'
        }

        It "Writes nothing to the output stream" {
            Write-FakeLog -Message 'Quiet' | Should -BeNullOrEmpty
        }

        It "Writes to the [ <Level> ] stream" -ForEach @(
            @{ Level = 'Warning'; Stream = 3 }
            @{ Level = 'Debug';   Stream = 5 }
        ) {
            # -Debug prompts in Windows PowerShell 5.1 (Inquire), the preference is used instead
            $SavedPreference = $Global:DebugPreference
            try {
                $Global:DebugPreference = 'Continue'
                $Output = switch ($Stream) {
                    3 { Write-FakeLog -Message 'Message' -Level $Level -WarningAction Continue 3>&1 }
                    5 { Write-FakeLog -Message 'Message' -Level $Level 5>&1 }
                }
            }
            finally { $Global:DebugPreference = $SavedPreference }
            "$Output" | Should -BeExactly 'Message'
        }

        It "Uses the verbose preference of the calling public function" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse }
            $Output = Get-FakePlace -Quantity 1 -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] }
            ($Output.Message -join "`n") | Should -Match '\[ Get-FakePlace \] - Generating records with the \[ /places \] resource'
        }

    }

}
