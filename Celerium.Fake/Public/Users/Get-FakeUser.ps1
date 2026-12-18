function Get-FakeUser {
<#
    .SYNOPSIS
        Generates randomized user records using the Faker API

    .DESCRIPTION
        The Get-FakeUser cmdlet invokes the GET method of the Faker API /users resource
        & returns randomly generated user account information

        Each user has the id, uuid, firstname, lastname, username, password, email, ip,
        macAddress, website, & image properties

        The generated passwords are random test data & are not secrets

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of user records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the user records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Gender
        The gender of the generated users

        Allowed values:
        'male', 'female'

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeUser

        Returns 10 users that use the en_US locale

    .EXAMPLE
        Get-FakeUser -Quantity 100 -Gender 'male'

        Returns 100 male users

    .NOTES
        Endpoint : GET /api/v2/users

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Users/Get-FakeUser.html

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
        [ValidateSet('male', 'female')]
        [string]$Gender,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        # ValidateSet is not case sensitive & the Faker API ignores values that are not lowercase
        if ($PSBoundParameters.ContainsKey('Gender')) { $PSBoundParameters['Gender'] = $Gender.ToLowerInvariant() }

        $InvokeParams = @{
            ResourceURI = '/users'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
