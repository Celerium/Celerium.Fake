function Get-FakePerson {
<#
    .SYNOPSIS
        Generates randomized person records using the Faker API

    .DESCRIPTION
        The Get-FakePerson cmdlet invokes the GET method of the Faker API /persons resource
        & returns randomly generated personal information

        Each person has the id, firstname, lastname, email, phone, birthday, gender, address,
        website, & image properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of person records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the person records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Gender
        The gender of the generated persons

        Allowed values:
        'male', 'female', 'other'

    .PARAMETER BirthdayStart
        The earliest birthday of the generated persons, only the date is sent (yyyy-MM-dd)

        The Faker API default is 90 years ago

    .PARAMETER BirthdayEnd
        The latest birthday of the generated persons, only the date is sent (yyyy-MM-dd)

        The Faker API default is today
        BirthdayEnd cannot be earlier than BirthdayStart

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakePerson

        Returns 10 persons that use the en_US locale

    .EXAMPLE
        Get-FakePerson -Quantity 10 -Locale 'en_US' -Gender 'female'

        Returns 10 female persons that use the en_US locale

    .EXAMPLE
        Get-FakePerson -Quantity 5 -BirthdayStart '1990-01-01' -BirthdayEnd '1999-12-31'

        Returns 5 persons that were born in the 1990s

    .NOTES
        Endpoint : GET /api/v2/persons

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Persons/Get-FakePerson.html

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
        [ValidateSet('male', 'female', 'other')]
        [string]$Gender,

        [Parameter(Mandatory = $false)]
        [datetime]$BirthdayStart,

        [Parameter(Mandatory = $false)]
        [datetime]$BirthdayEnd,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        # The Faker API returns a 500 error when the range is reversed
        if ($PSBoundParameters.ContainsKey('BirthdayStart') -and $PSBoundParameters.ContainsKey('BirthdayEnd') -and $BirthdayStart.Date -gt $BirthdayEnd.Date) {
            throw "BirthdayStart [ $($BirthdayStart.ToString('yyyy-MM-dd')) ] cannot be later than BirthdayEnd [ $($BirthdayEnd.ToString('yyyy-MM-dd')) ]"
        }

        # ValidateSet is not case sensitive & the Faker API ignores values that are not lowercase
        if ($PSBoundParameters.ContainsKey('Gender')) { $PSBoundParameters['Gender'] = $Gender.ToLowerInvariant() }

        $InvokeParams = @{
            ResourceURI = '/persons'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
