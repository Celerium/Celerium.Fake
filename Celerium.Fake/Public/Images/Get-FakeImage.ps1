function Get-FakeImage {
<#
    .SYNOPSIS
        Generates randomized image records using the Faker API

    .DESCRIPTION
        The Get-FakeImage cmdlet invokes the GET method of the Faker API /images resource
        & returns randomly generated image information

        Each image has the title, description, & url properties. The url points to an
        image of the requested size, the image itself is not downloaded

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of image records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the image records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER ImageType
        The type of image, sent as the _type parameter

        Allowed values:
        'any', 'pokemon'

    .PARAMETER Width
        The width of the image in pixels

        The Faker API default is 640

    .PARAMETER Height
        The height of the image in pixels

        The Faker API default is 480

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeImage

        Returns 10 images that are 640 x 480 pixels

    .EXAMPLE
        Get-FakeImage -Quantity 5 -ImageType 'any' -Width 300 -Height 300

        Returns 5 images that are 300 x 300 pixels

    .EXAMPLE
        Get-FakeImage -Quantity 3 -ImageType 'pokemon'

        Returns 3 Pokemon images

    .NOTES
        Endpoint : GET /api/v2/images

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Images/Get-FakeImage.html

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
        [ValidateSet('any', 'pokemon')]
        [string]$ImageType,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Width,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Height,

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
        if ($PSBoundParameters.ContainsKey('ImageType')) { $PSBoundParameters['ImageType'] = $ImageType.ToLowerInvariant() }

        $InvokeParams = @{
            ResourceURI = '/images'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters -NameMap @{ ImageType = '_type' }
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
