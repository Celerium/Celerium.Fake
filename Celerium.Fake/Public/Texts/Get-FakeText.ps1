function Get-FakeText {
<#
    .SYNOPSIS
        Generates randomized text records using the Faker API

    .DESCRIPTION
        The Get-FakeText cmdlet invokes the GET method of the Faker API /texts resource
        & returns randomly generated text content

        Each text has the title, author, genre, & content properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of text records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the text records, such as en_US or it_IT

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Characters
        The maximum number of characters of the content of each text

        The Faker API default is 200

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeText

        Returns 10 texts with up to 200 characters of content

    .EXAMPLE
        Get-FakeText -Quantity 3 -Locale 'it_IT' -Characters 250

        Returns 3 texts that use the it_IT locale with up to 250 characters of content

    .NOTES
        Endpoint : GET /api/v2/texts

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Texts/Get-FakeText.html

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
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Characters,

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
            ResourceURI = '/texts'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
