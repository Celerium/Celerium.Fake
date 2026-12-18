function Get-FakeBaseURI {
<#
    .SYNOPSIS
        Shows the Faker API base URI

    .DESCRIPTION
        The Get-FakeBaseURI cmdlet shows the Faker API base URI from
        the global variable

    .EXAMPLE
        Get-FakeBaseURI

        Shows the Faker API base URI value defined in the global variable, such as https://fakerapi.it/api/v2

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeBaseURI.html
#>

    [CmdletBinding()]
    [OutputType([string])]
    param ()

    begin {}

    process {

        if ([bool]$FakeModuleBaseURI) { $FakeModuleBaseURI }
        else { Write-Warning "The Faker API base URI is not set. Run Add-FakeBaseURI to set the base URI." }

    }

    end {}

}
