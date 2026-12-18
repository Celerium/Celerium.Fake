function Get-FakeUriParameter {
<#
    .SYNOPSIS
        Gets the Faker API query string parameters from a public function

    .DESCRIPTION
        The Get-FakeUriParameter cmdlet filters the bound parameters of a public
        function down to only the ones that are sent as Faker API query string parameters
        & converts their PowerShell names to the Faker API names

        PowerShell common parameters, module parameters (Raw), & any parameter defined with
        -Exclude are removed

        A parameter without a mapping is converted from PascalCase to the underscore prefixed
        snake_case name used by the Faker API, such as Quantity = _quantity & CategoriesType = _categories_type

        The parameters are returned in an ordered dictionary sorted by their Faker API name so that
        the same request always creates the same query string

        This is an internal helper function that is used by all public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters dictionary of the calling function

    .PARAMETER Exclude
        Names of parameters that are not Faker API query string parameters

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to a Faker API parameter name

        Used when the Faker API name is not the snake_case version of the PowerShell name, such as ImageType = _type

    .EXAMPLE
        Get-FakeUriParameter -BoundParameter $PSBoundParameters

        Returns an ordered dictionary such as @{ _locale = 'fr_FR'; _quantity = 5 }

    .EXAMPLE
        Get-FakeUriParameter -BoundParameter $PSBoundParameters -Exclude 'Field' -NameMap @{ ImageType = '_type' }

        Returns the bound parameters except the Field parameter, ImageType is sent as _type

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeUriParameter.html
#>

    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.IDictionary]$BoundParameter,

        [Parameter(Mandatory = $false)]
        [string[]]$Exclude = @(),

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{}
    )

    begin {

        $ExcludedParameters = @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm',
            'Raw'
        ) + $Exclude

    }

    process {

        $Parameters = @{}

        foreach ($Key in @($BoundParameter.Keys)) {

            if ($ExcludedParameters -contains $Key) { continue }

            $ApiName = if ($NameMap.ContainsKey($Key)) { $NameMap[$Key] }
                       else { '_' + ($Key -creplace '(?<=[a-z0-9])([A-Z])', '_$1').ToLowerInvariant() }

            $Parameters[$ApiName] = $BoundParameter[$Key]

        }

        $Names = [string[]]@($Parameters.Keys)
        [System.Array]::Sort($Names, [System.StringComparer]::Ordinal)

        $UriFilter = [ordered]@{}
        foreach ($Name in $Names) { $UriFilter[$Name] = $Parameters[$Name] }

        return $UriFilter

    }

    end {}

}
