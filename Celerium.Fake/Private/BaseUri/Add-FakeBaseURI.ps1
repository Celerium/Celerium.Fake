function Add-FakeBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Faker API connection

    .DESCRIPTION
        The Add-FakeBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all Faker API calls

        The base URI includes the version of the Faker API, by default https://fakerapi.it/api/v2 is used

        Only the scheme, host, & path of the URL are kept, a trailing slash is removed

    .PARAMETER BaseURI
        Sets the base URI for the Faker API connection

        The URL must use https, a self hosted Faker API instance can be used

        Default value: https://fakerapi.it/api/v2

    .EXAMPLE
        Add-FakeBaseURI

        The base URI will use https://fakerapi.it/api/v2

    .EXAMPLE
        'https://faker.example.org/api/v2' | Add-FakeBaseURI

        The base URI is passed in from the pipeline and will use https://faker.example.org/api/v2

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Add-FakeBaseURI.html

    .LINK
        https://fakerapi.it/#base-url
#>

    [CmdletBinding()]
    [Alias('Set-FakeBaseURI')]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://fakerapi.it/api/v2'
    )

    begin {}

    process {

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://fakerapi.it/api/v2"
        }

        # The query string & a trailing slash are removed
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        Write-FakeLog -FunctionName $MyInvocation.MyCommand.Name -Message "Using URI [ $NormalizedUri ]"
        Set-Variable -Name 'FakeModuleBaseURI' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
