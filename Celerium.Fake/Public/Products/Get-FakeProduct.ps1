function Get-FakeProduct {
<#
    .SYNOPSIS
        Generates randomized product records using the Faker API

    .DESCRIPTION
        The Get-FakeProduct cmdlet invokes the GET method of the Faker API /products resource
        & returns randomly generated products

        Each product has the id, name, description, ean, upc, image, images, net_price, taxes,
        price, categories, & tags properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of product records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the product records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER PriceMin
        The minimum net price of the generated products, such as 10.35

        The Faker API default is 0.01

    .PARAMETER PriceMax
        The maximum net price of the generated products, such as 10320.99

        The Faker API does not use a maximum by default
        PriceMax cannot be lower than PriceMin

    .PARAMETER Taxes
        The tax percentage used to calculate the price of the generated products, such as 10 or 10.5

        The Faker API default is 22. The Faker API does not limit the value, decimals,
        negative values, & values above 100 are accepted

        The Faker API ignores a value of 0 & uses the default, so 0 is sent as 0.0

    .PARAMETER CategoriesType
        The format of the categories of the generated products

        The Faker API default is integer

        Allowed values:
        'integer', 'string', 'uuid'

    .PARAMETER CategoriesNumber
        The number of categories of each generated product

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeProduct

        Returns 10 products that use the en_US locale

    .EXAMPLE
        Get-FakeProduct -Quantity 10 -Taxes 10 -CategoriesType 'string'

        Returns 10 products with a 10 percent tax & categories that are strings

    .EXAMPLE
        Get-FakeProduct -Quantity 5 -PriceMin 20.50 -PriceMax 99.99 -CategoriesNumber 2

        Returns 5 products with a net price between 20.50 & 99.99 that each have 2 categories

    .NOTES
        Endpoint : GET /api/v2/products

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Products/Get-FakeProduct.html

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
        [ValidateRange(0, [double]::MaxValue)]
        [double]$PriceMin,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [double]::MaxValue)]
        [double]$PriceMax,

        [Parameter(Mandatory = $false)]
        [ValidateScript({ -not [double]::IsNaN($_) -and -not [double]::IsInfinity($_) })]
        [double]$Taxes,

        [Parameter(Mandatory = $false)]
        [ValidateSet('integer', 'string', 'uuid')]
        [string]$CategoriesType,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$CategoriesNumber,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        if ($PSBoundParameters.ContainsKey('PriceMin') -and $PSBoundParameters.ContainsKey('PriceMax') -and $PriceMin -gt $PriceMax) {
            throw "PriceMin [ $PriceMin ] cannot be greater than PriceMax [ $PriceMax ]"
        }

        # ValidateSet is not case sensitive & the Faker API ignores values that are not lowercase
        if ($PSBoundParameters.ContainsKey('CategoriesType')) { $PSBoundParameters['CategoriesType'] = $CategoriesType.ToLowerInvariant() }

        # The Faker API treats _taxes=0 as not set & uses its default of 22, 0.0 is honored
        if ($PSBoundParameters.ContainsKey('Taxes') -and $Taxes -eq 0) { $PSBoundParameters['Taxes'] = '0.0' }

        $InvokeParams = @{
            ResourceURI = '/products'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
