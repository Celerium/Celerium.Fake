function Get-FakeLocale {
<#
    .SYNOPSIS
        Lists the documented Faker API locales

    .DESCRIPTION
        The Get-FakeLocale cmdlet lists the locales that are documented by the Faker API,
        such as en_US, fr_FR, or it_IT

        The list is stored in the Resources folder of the module, no request is sent to the Faker API

        A locale is used with the -Locale parameter of every Get-Fake* function that generates data
        The Faker API can support locales that are not listed & ignores an unknown locale (en_US is used)

    .PARAMETER Name
        Filters the locales by name, wildcards are supported

    .EXAMPLE
        Get-FakeLocale

        Lists every documented locale

    .EXAMPLE
        Get-FakeLocale -Name 'fr_*'

        Lists the French locales, such as fr_BE, fr_CA, fr_CH, & fr_FR

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeLocale.html

    .LINK
        https://fakerapi.it/#params_locale
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name = '*'
    )

    begin {}

    process {

        $Reference = Import-PowerShellDataFile -Path (Get-FakeResourcePath -Name 'FakeApiReference.psd1')

        $Reference.Locales | Where-Object { $_ -like $Name }

    }

    end {}

}
