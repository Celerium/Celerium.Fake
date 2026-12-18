function Get-FakeBook {
<#
    .SYNOPSIS
        Generates randomized book records using the Faker API

    .DESCRIPTION
        The Get-FakeBook cmdlet invokes the GET method of the Faker API /books resource
        & returns randomly generated books

        Each book has the id, title, author, genre, description, isbn, image, published, & publisher properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of book records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the book records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeBook

        Returns 10 books that use the en_US locale

    .EXAMPLE
        Get-FakeBook -Quantity 25 -Locale 'it_IT'

        Returns 25 books that use the it_IT locale

    .NOTES
        Endpoint : GET /api/v2/books

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Books/Get-FakeBook.html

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
            ResourceURI = '/books'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
