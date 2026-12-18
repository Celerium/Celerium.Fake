<#
.SYNOPSIS
    Pester tests for every public function

.DESCRIPTION
    Pester tests that verify every Faker API resource in the endpoints.csv file has a public function,
    that each function requests the expected resource with the expected query string parameters,
    & that invalid input is rejected before a request is sent

    Invoke-WebRequest is mocked in every test, no real API calls are ever made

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

    NAME: PublicFunctions.Tests.ps1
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

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $Endpoints      = (Get-TestEndpointData).Endpoints

    # Functions that call the Faker API (every endpoint function except the /custom function needs no mandatory parameter)
    $StandardEndpoints = @($Endpoints | Where-Object { $_.FunctionName -ne 'Get-FakeCustomData' })

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    Add-FakeBaseURI

    $BaseUri    = 'https://fakerapi.it/api/v2'
    $Endpoints  = (Get-TestEndpointData).Endpoints

    Mock Start-Sleep -ModuleName $ModuleName {}
    Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content (New-FakeApiContent -Data @( @{ id = 1 }, @{ id = 2 } )) }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] public functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('public') {

    Context "[ endpoints.csv ] tracking" {

        It "Tracks every Faker API v2 resource" {
            @($Endpoints.EndpointUri | Sort-Object) | Should -Be @(
                '/api/v2/addresses', '/api/v2/books', '/api/v2/companies', '/api/v2/creditCards', '/api/v2/custom', '/api/v2/images',
                '/api/v2/persons', '/api/v2/places', '/api/v2/products', '/api/v2/texts', '/api/v2/users'
            )
        }

        It "Uses only the GET method" {
            @($Endpoints.HttpMethod | Select-Object -Unique) | Should -Be @('GET')
        }

        It "Has a row for every exported function" {
            $Rows = (Get-TestEndpointData).Rows
            foreach ($Function in (Get-Module -Name $ModuleName).ExportedFunctions.Keys) {
                $Rows.Function | Should -Contain $Function
            }
        }

    }

    Context "[ <FunctionName> ] requests [ <EndpointUri> ]" -ForEach $Endpoints {

        It "Is exported" {
            Get-Command -Name $FunctionName -Module $ModuleName | Should -Not -BeNullOrEmpty
        }

        It "Documents the endpoint in the help notes" {
            ((Get-Help -Name $FunctionName -Full).alertSet.alert.text -join "`n") | Should -Match ([regex]::Escape("Endpoint : $HttpMethod $EndpointUri") + '(\s|$)')
        }

        It "Has the Quantity, Locale, Seed, & Raw parameters" {
            $Parameters = (Get-Command -Name $FunctionName).Parameters.Keys
            foreach ($Name in 'Quantity', 'Locale', 'Seed', 'Raw') { $Parameters | Should -Contain $Name }
        }

    }

    Context "[ <FunctionName> ] default request" -ForEach $StandardEndpoints {

        It "Sends a GET request to [ <EndpointUri> ] without query string parameters" {
            & $FunctionName > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'GET' -and "$Uri" -eq "$BaseUri$ResourceUri" }
        }

        It "Sends the common query string parameters" {
            & $FunctionName -Quantity 5 -Locale 'fr_FR' -Seed 42 > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq "$BaseUri$($ResourceUri)?_locale=fr_FR&_quantity=5&_seed=42" }
        }

        It "Returns the generated records" {
            @(& $FunctionName).id | Should -Be @(1, 2)
        }

        It "Returns the full response with -Raw" {
            $Result = & $FunctionName -Raw
            $Result.status | Should -Be 'OK'
            @($Result.data).Count | Should -Be 2
        }

        It "Accepts the quantity boundaries [ 1 ] & [ 1000 ]" {
            { & $FunctionName -Quantity 1 } | Should -Not -Throw
            { & $FunctionName -Quantity 1000 } | Should -Not -Throw
        }

        It "Rejects the quantity [ <_> ] before a request is sent" -ForEach 0, 1001, -1 {
            { & $FunctionName -Quantity $_ } | Should -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Accepts the locale [ <_> ]" -ForEach 'en_US', 'sr_Latn_RS', 'sr_Cyrl_RS' {
            { & $FunctionName -Locale $_ } | Should -Not -Throw
        }

        It "Rejects the locale [ <_> ] before a request is sent" -ForEach 'english', 'en-US', 'EN_us', 'fr_fr', 'sr_latn_RS', '' {
            { & $FunctionName -Locale $_ } | Should -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Throws when the Faker API returns an error" {
            Add-FakeHttpException
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Not Found')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 404; Headers = @{} }
                throw $Ex
            }
            { & $FunctionName -WarningAction SilentlyContinue } | Should -Throw "*404*$ResourceUri*"
        }

    }

    Context "Endpoint specific parameters" {

        It "[ <Command> ] sends [ <Expected> ]" -ForEach @(
            @{ Command = { Get-FakeAddress -CountryCode 'FR' };                                                 Expected = '/addresses?_country_code=FR' }
            @{ Command = { Get-FakeAddress -CountryCode 'fr' };                                                 Expected = '/addresses?_country_code=fr' }
            @{ Command = { Get-FakeAddress -CountryCode 'en_US' -Locale 'fr_FR' };                              Expected = '/addresses?_country_code=en_US&_locale=fr_FR' }
            @{ Command = { Get-FakeImage -ImageType 'pokemon' -Width 300 -Height 200 };                         Expected = '/images?_height=200&_type=pokemon&_width=300' }
            @{ Command = { Get-FakeImage -ImageType 'any' };                                                    Expected = '/images?_type=any' }
            @{ Command = { Get-FakePerson -Gender 'other' -BirthdayStart '1990-01-01' -BirthdayEnd '1999-12-31' }; Expected = '/persons?_birthday_end=1999-12-31&_birthday_start=1990-01-01&_gender=other' }
            @{ Command = { Get-FakePerson -Gender 'female' -Quantity 10 -Locale 'en_US' };                      Expected = '/persons?_gender=female&_locale=en_US&_quantity=10' }
            @{ Command = { Get-FakePerson -BirthdayStart '2000-06-15' -BirthdayEnd '2000-06-15' };              Expected = '/persons?_birthday_end=2000-06-15&_birthday_start=2000-06-15' }
            @{ Command = { Get-FakeProduct -PriceMin 20.5 -PriceMax 10320.99 -Taxes 10 -CategoriesType 'uuid' -CategoriesNumber 3 }; Expected = '/products?_categories_number=3&_categories_type=uuid&_price_max=10320.99&_price_min=20.5&_taxes=10' }
            @{ Command = { Get-FakeProduct -Taxes 0 -CategoriesType 'string' };                                 Expected = '/products?_categories_type=string&_taxes=0.0' }
            @{ Command = { Get-FakeProduct -Taxes 10.5 };                                                       Expected = '/products?_taxes=10.5' }
            @{ Command = { Get-FakeProduct -Taxes 150 };                                                        Expected = '/products?_taxes=150' }
            @{ Command = { Get-FakeProduct -Taxes -5 };                                                         Expected = '/products?_taxes=-5' }
            @{ Command = { Get-FakeText -Characters 250 -Locale 'it_IT' };                                      Expected = '/texts?_characters=250&_locale=it_IT' }
            @{ Command = { Get-FakeUser -Gender 'male' -Quantity 100 };                                         Expected = '/users?_gender=male&_quantity=100' }
            @{ Command = { Get-FakeImage -ImageType 'POKEMON' };                                                Expected = '/images?_type=pokemon' }
            @{ Command = { Get-FakeProduct -CategoriesType 'UUID' };                                            Expected = '/products?_categories_type=uuid' }
            @{ Command = { Get-FakePerson -Gender 'Female' };                                                   Expected = '/persons?_gender=female' }
            @{ Command = { Get-FakeUser -Gender 'MALE' };                                                       Expected = '/users?_gender=male' }
        ) {
            & $Command > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq "$BaseUri$Expected" }
        }

        It "[ <Command> ] is rejected before a request is sent" -ForEach @(
            @{ Command = { Get-FakeAddress -CountryCode 'FRA' } }
            @{ Command = { Get-FakeAddress -CountryCode 'FR_fr' } }
            @{ Command = { Get-FakeImage -ImageType 'kittens' } }
            @{ Command = { Get-FakeImage -Width 0 } }
            @{ Command = { Get-FakeImage -Height -1 } }
            @{ Command = { Get-FakePerson -Gender 'unknown' } }
            @{ Command = { Get-FakePerson -BirthdayStart '2010-01-01' -BirthdayEnd '2000-01-01' } }
            @{ Command = { Get-FakePerson -BirthdayStart 'not a date' } }
            @{ Command = { Get-FakeProduct -PriceMin 10 -PriceMax 5 } }
            @{ Command = { Get-FakeProduct -PriceMin -1 } }
            @{ Command = { Get-FakeProduct -Taxes ([double]::NaN) } }
            @{ Command = { Get-FakeProduct -Taxes ([double]::PositiveInfinity) } }
            @{ Command = { Get-FakeProduct -Taxes 'abc' } }
            @{ Command = { Get-FakeProduct -CategoriesType 'number' } }
            @{ Command = { Get-FakeProduct -CategoriesNumber 0 } }
            @{ Command = { Get-FakeText -Characters 0 } }
            @{ Command = { Get-FakeUser -Gender 'other' } }
        ) {
            $Command | Should -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Explains a reversed range [ <Command> ]" -ForEach @(
            @{ Command = { Get-FakePerson -BirthdayStart '2010-01-01' -BirthdayEnd '2000-01-01' }; Message = '*BirthdayStart*2010-01-01*BirthdayEnd*2000-01-01*' }
            @{ Command = { Get-FakeProduct -PriceMin 10 -PriceMax 5 };                            Message = '*PriceMin*10*PriceMax*5*' }
        ) {
            $Command | Should -Throw $Message
        }

        It "Does not accept parameters of other resources [ <Command> ]" -ForEach @(
            @{ Command = { Get-FakePlace -Gender 'male' } }
            @{ Command = { Get-FakeBook -Characters 10 } }
            @{ Command = { Get-FakeUser -BirthdayStart '2000-01-01' } }
            @{ Command = { Get-FakePerson -ImageType 'any' } }
        ) {
            $Command | Should -Throw '*parameter*'
        }

    }

    Context "[ Get-FakeCustomData ] custom fields" {

        It "Sends the fields in order after the common parameters" {
            Get-FakeCustomData -Field ([ordered]@{ name = 'firstName'; surname = 'lastName'; from = 'country'; birthday = 'date'; vatId = 'vat' }) -Quantity 100 > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                "$Uri" -eq "$BaseUri/custom?_quantity=100&name=firstName&surname=lastName&from=country&birthday=date&vatId=vat"
            }
        }

        It "Url encodes the field names" {
            Get-FakeCustomData -Field ([ordered]@{ ('caf' + [char]0x00E9) = 'city'; 'zip-code' = 'postcode' }) > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                ([uri]$Uri).OriginalString -eq "$BaseUri/custom?caf%C3%A9=city&zip-code=postcode"
            }
        }

        It "Accepts a field type that is not documented" {
            Get-FakeCustomData -Field @{ color = 'hexColor' } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq "$BaseUri/custom?color=hexColor" }
        }

        It "Explains that a field type is not documented in the verbose stream" {
            $Output = Get-FakeCustomData -Field @{ color = 'hexColor' } -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] }
            ($Output.Message -join "`n") | Should -Match 'hexColor.*not a documented field type'
        }

        It "Returns the generated records & the full response with -Raw" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content (New-FakeApiContent -Data @( @{ name = 'Ike'; when = @{ date = '2004-03-14 11:44:16.000000'; timezone = 'UTC' } } )) }
            $Result = Get-FakeCustomData -Field ([ordered]@{ name = 'name'; when = 'dateTime' })
            $Result.name | Should -Be 'Ike'
            $Result.when.timezone | Should -Be 'UTC'
            (Get-FakeCustomData -Field @{ name = 'name' } -Raw).total | Should -Be 1
        }

        It "Rejects the field name [ <Name> ]" -ForEach @(
            @{ Name = '_quantity';  Message = '*underscore*' }
            @{ Name = '_custom';    Message = '*underscore*' }
            @{ Name = 'first name'; Message = '*whitespace*' }
            @{ Name = 'first.name'; Message = '*period*' }
            @{ Name = 'a[b]';       Message = '*square brackets*' }
            @{ Name = ' ';          Message = '*cannot be empty*' }
        ) {
            { Get-FakeCustomData -Field @{ $Name = 'firstName' } } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Rejects the field type [ <_> ]" -ForEach 'first Name', '1name', 'first-name', 'name&x=1', '' {
            { Get-FakeCustomData -Field @{ field = $_ } } | Should -Throw '*field type*not valid*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Requires at least one field" {
            { Get-FakeCustomData -Field @{} } | Should -Throw
            { Get-FakeCustomData -Field $null } | Should -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ Get-FakeLocale ] & [ Get-FakeCustomFieldType ] reference data" {

        It "Lists the documented locales without a request" {
            $Locales = @(Get-FakeLocale)
            $Locales | Should -Contain 'en_US'
            $Locales | Should -Contain 'sr_Latn_RS'
            $Locales.Count | Should -BeGreaterOrEqual 70
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Filters the locales with a wildcard" {
            @(Get-FakeLocale -Name 'fr_*') | Should -Be @('fr_BE', 'fr_CA', 'fr_FR', 'fr_CH' | Sort-Object)
        }

        It "Lists only locales that are accepted by the -Locale parameter" {
            $Pattern = ((Get-Command -Name Get-FakePerson).Parameters['Locale'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidatePatternAttribute] }).RegexPattern
            foreach ($Locale in Get-FakeLocale) { $Locale | Should -MatchExactly $Pattern }
        }

        It "Completes the -Locale parameter" {
            $Completion = TabExpansion2 -inputScript 'Get-FakePerson -Locale it_' -cursorColumn 26
            @($Completion.CompletionMatches.CompletionText) | Should -Be @('it_CH', 'it_IT')
        }

        It "Lists the documented custom field types without a request" {
            $Types = @(Get-FakeCustomFieldType)
            $Types.Count | Should -BeGreaterOrEqual 50
            ($Types | Where-Object { $_.Name -eq 'firstName' }).Alias | Should -Be 'first_name'
            foreach ($Name in 'lastName', 'country', 'date', 'vat', 'userName', 'iban') { $Types.Name | Should -Contain $Name }
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Filters the custom field types by name or alias" {
            @(Get-FakeCustomFieldType -Name '*email*').Name | Should -Be @('companyEmail', 'email', 'freeEmail')
            @(Get-FakeCustomFieldType -Name 'street_name').Name | Should -Be @('streetName')
        }

        It "Lists only field types that are accepted by Get-FakeCustomData" {
            foreach ($Type in Get-FakeCustomFieldType) {
                $Type.Name | Should -Match '^[A-Za-z][A-Za-z0-9_]*$'
                if ($Type.Alias) { $Type.Alias | Should -Match '^[A-Za-z][A-Za-z0-9_]*$' }
            }
        }

    }

}
