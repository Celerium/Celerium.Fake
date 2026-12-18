function Get-FakeAddress {
<#
    .SYNOPSIS
        Generates randomized address records using the Faker API

    .DESCRIPTION
        The Get-FakeAddress cmdlet invokes the GET method of the Faker API /addresses resource
        & returns randomly generated addresses

        Each address has the id, street, streetName, buildingNumber, city, zipcode, country,
        country_code, latitude, & longitude properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of address records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the address records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER CountryCode
        Forces the country of the generated addresses

        Use an ISO 3166-1 two letter country code such as FR or a locale such as en_US

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeAddress

        Returns 10 addresses that use the en_US locale

    .EXAMPLE
        Get-FakeAddress -Quantity 5 -Locale 'fr_FR' -CountryCode 'FR'

        Returns 5 French addresses located in France

    .EXAMPLE
        Get-FakeAddress -Quantity 1 -Seed 12345 -Raw

        Returns the full response, the same address is returned every time the seed 12345 is used

    .NOTES
        Endpoint : GET /api/v2/addresses

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Addresses/Get-FakeAddress.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^([A-Za-z]{2}|[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2})$', Options = 'None')]
        [string]$CountryCode,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/addresses'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
