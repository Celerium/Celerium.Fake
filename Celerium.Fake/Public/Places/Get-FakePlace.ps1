function Get-FakePlace {
<#
    .SYNOPSIS
        Generates randomized geographical place records using the Faker API

    .DESCRIPTION
        The Get-FakePlace cmdlet invokes the GET method of the Faker API /places resource
        & returns randomly generated geographical places

        Each place has the latitude & longitude properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of place records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the place records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakePlace

        Returns 10 places

    .EXAMPLE
        Get-FakePlace -Quantity 100 -Seed 42

        Returns 100 places, the same places are returned every time the seed 42 is used

    .NOTES
        Endpoint : GET /api/v2/places

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Places/Get-FakePlace.html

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
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/places'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
