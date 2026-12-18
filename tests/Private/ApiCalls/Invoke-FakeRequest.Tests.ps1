<#
.SYNOPSIS
    Pester tests for the Invoke-FakeRequest function

.DESCRIPTION
    Pester tests for the Invoke-FakeRequest function

    No real API calls are made, Invoke-WebRequest is mocked in every test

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

    NAME: Invoke-FakeRequest.Tests.ps1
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
    Add-FakeHttpException

    Add-FakeBaseURI -BaseURI 'https://faker.example.org/api/v2'

    function New-HttpError {
        # Creates the error that Invoke-WebRequest throws for an unsuccessful HTTP response
        param ([int]$Status, [string]$Body, [hashtable]$Headers = @{})
        $Ex = [FakeHttpException]::new("Response status code does not indicate success: $Status")
        $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = $Headers }
        $Record = [System.Management.Automation.ErrorRecord]::new($Ex, 'WebCmdletWebResponseException', 'InvalidOperation', $null)
        if ($Body) { $Record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new($Body) }
        return $Record
    }

    Mock Start-Sleep -ModuleName $ModuleName {}

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse }
        }

        AfterEach {
            Add-FakeBaseURI -BaseURI 'https://faker.example.org/api/v2'
        }

        It "Throws when the base uri is not set" {
            Remove-FakeBaseURI
            { Invoke-FakeRequest -ResourceURI '/persons' } | Should -Throw '*Add-FakeBaseURI*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Sends a GET request with the query string, the Accept header, & the user agent" {
            Invoke-FakeRequest -ResourceURI '/persons' -UriFilter ([ordered]@{ '_gender' = 'female'; '_quantity' = 2 }) > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and "$Uri" -eq 'https://faker.example.org/api/v2/persons?_gender=female&_quantity=2' -and
                $Headers['Accept'] -eq 'application/json' -and $UserAgent -match '^Celerium.Fake/' -and $UseBasicParsing
            }
        }

        It "Does not send an authentication header" {
            Invoke-FakeRequest -ResourceURI '/persons' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                @($Headers.Keys) -join ',' -eq 'Accept'
            }
        }

        It "Adds a missing leading slash & does not add an empty query string" {
            Invoke-FakeRequest -ResourceURI 'places' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://faker.example.org/api/v2/places' }
        }

        It "Stores the request in the Invoke_FakeRequest_Parameters variable" {
            Invoke-FakeRequest -ResourceURI '/books' -UriFilter @{ '_quantity' = 3 } > $null
            (Get-Variable -Name 'Invoke_FakeRequest_Parameters' -Scope Global -ValueOnly).Uri | Should -Be 'https://faker.example.org/api/v2/books?_quantity=3'
        }

    }

    Context "[ $CommandName ] response handling" {

        It "Returns the generated records" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content (New-FakeApiContent -Data @( @{ id = 1; name = 'a' }, @{ id = 2; name = 'b' } )) }
            $Result = @(Invoke-FakeRequest -ResourceURI '/persons')
            $Result.Count | Should -Be 2
            $Result.name | Should -Be @('a', 'b')
        }

        It "Returns a single record as a single object" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content (New-FakeApiContent -Data @( @{ id = 7 } )) }
            (Invoke-FakeRequest -ResourceURI '/persons').id | Should -Be 7
        }

        It "Returns the full response with -Raw" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content (New-FakeApiContent -Data @( @{ id = 1 }, @{ id = 2 } ) -Locale 'fr_FR') }
            $Result = Invoke-FakeRequest -ResourceURI '/persons' -Raw
            $Result.status | Should -Be 'OK'
            $Result.code | Should -Be 200
            $Result.locale | Should -Be 'fr_FR'
            $Result.total | Should -Be 2
            @($Result.data).Count | Should -Be 2
        }

        It "Returns nothing for an empty data array" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '{"status":"OK","code":200,"total":0,"data":[]}' }
            Invoke-FakeRequest -ResourceURI '/persons' | Should -BeNullOrEmpty
        }

        It "Decodes non ASCII characters as UTF-8" {
            $Name = 'Zo' + [char]0x00E9
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content ('{"status":"OK","code":200,"total":1,"data":[{"firstname":"' + $Name + '"}]}') }
            (Invoke-FakeRequest -ResourceURI '/persons').firstname | Should -Be $Name
        }

        It "Throws for an empty response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '' }
            { Invoke-FakeRequest -ResourceURI '/persons' } | Should -Throw '*empty response*'
        }

        It "Throws for a response that is not JSON" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '<html>maintenance</html>' -ContentType 'text/html' }
            { Invoke-FakeRequest -ResourceURI '/persons' } | Should -Throw '*not valid JSON*'
        }

        It "Throws for a response without a data property [ <Name> ]" -ForEach @(
            @{ Name = 'object'; Content = '{"status":"OK","code":200}' }
            @{ Name = 'array';  Content = '[{"id":1}]' }
            @{ Name = 'value';  Content = '42' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content $Content }
            { Invoke-FakeRequest -ResourceURI '/persons' } | Should -Throw '*without a data property*'
        }

        It "Throws for a response that does not have an OK status" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '{"status":"ERROR","code":422,"data":[]}' }
            { Invoke-FakeRequest -ResourceURI '/persons' } | Should -Throw '*status*ERROR*422*'
        }

        It "Throws for a malformed response envelope [ <Name> ]" -ForEach @(
            @{ Name = 'missing status';     Content = '{"code":200,"total":1,"data":[{"id":1}]}';                   Message = '*status*' }
            @{ Name = 'contradictory code'; Content = '{"status":"OK","code":500,"total":1,"data":[{"id":1}]}';     Message = '*status*OK*500*' }
            @{ Name = 'null data';          Content = '{"status":"OK","code":200,"total":5,"data":null}';           Message = '*not an array*' }
            @{ Name = 'object data';        Content = '{"status":"OK","code":200,"total":1,"data":{"id":1}}';       Message = '*not an array*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content $Content }
            { Invoke-FakeRequest -ResourceURI '/persons' } | Should -Throw $Message
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Does not retry a [ <Status> ] response" -ForEach @(
            @{ Status = 400; Body = '{"message":"Bad Request"}';          Message = '*400*Bad Request*' }
            @{ Status = 404; Body = '{"message":"Resource not found"}';   Message = '*404*Resource not found*base URI*' }
            @{ Status = 500; Body = '{"message":"Server Error"}';         Message = '*500*Server Error*verify the parameter values*' }
            @{ Status = 418; Body = 'not json';                          Message = '*418*not json*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-HttpError -Status $Status -Body $Body) }
            { Invoke-FakeRequest -ResourceURI '/persons' -WarningAction SilentlyContinue } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Retries a [ <_> ] response & then succeeds" -ForEach 429, 502, 503, 504 {
            $Script:Attempt = 0
            $Status = $_
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) { throw (New-HttpError -Status $Status) }
                New-FakeWebResponse -Content (New-FakeApiContent -Data @( @{ id = 5 } ))
            }

            (Invoke-FakeRequest -ResourceURI '/persons' -WarningAction SilentlyContinue).id | Should -Be 5
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Retries a network error without a response" {
            $Script:Attempt = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) { throw [System.Net.WebException]::new('The remote name could not be resolved') }
                New-FakeWebResponse
            }

            (Invoke-FakeRequest -ResourceURI '/persons' -WarningAction SilentlyContinue).id | Should -Be 1
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Stops after the maximum number of retries" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-HttpError -Status 503) }
            { Invoke-FakeRequest -ResourceURI '/persons' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
        }

        It "Honors the Retry-After header when rate limited" {
            $Script:Attempt = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) { throw (New-HttpError -Status 429 -Headers @{ 'Retry-After' = '7' }) }
                New-FakeWebResponse
            }

            Invoke-FakeRequest -ResourceURI '/persons' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It "Honors a Retry-After header with an HTTP date" {
            $Script:Attempt = 0
            $RetryDate = [DateTimeOffset]::UtcNow.AddSeconds(30).ToString('r', [System.Globalization.CultureInfo]::InvariantCulture)
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) { throw (New-HttpError -Status 429 -Headers @{ 'Retry-After' = $RetryDate }) }
                New-FakeWebResponse
            }

            Invoke-FakeRequest -ResourceURI '/persons' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -ge 28 -and $Seconds -le 31 }
        }

        It "Reads the error message from the response stream when the error details are empty (Windows PowerShell)" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Response = [PSCustomObject]@{ StatusCode = 400; Headers = @{} }
                $Response | Add-Member -MemberType ScriptMethod -Name GetResponseStream -Value {
                    [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes('{"message":"Invalid request"}'))
                }
                $Ex = [FakeHttpException]::new('The remote server returned an error: (400) Bad Request.')
                $Ex.Response = $Response
                throw $Ex
            }
            { Invoke-FakeRequest -ResourceURI '/persons' -WarningAction SilentlyContinue } | Should -Throw '*400*Invalid request*'
        }

    }

}
