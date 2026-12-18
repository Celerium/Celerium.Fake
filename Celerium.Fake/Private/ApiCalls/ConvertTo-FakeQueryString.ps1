function ConvertTo-FakeQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters into a query string

    .DESCRIPTION
        The ConvertTo-FakeQueryString cmdlet converts & formats a dictionary of
        parameters into a url encoded query string that is later appended to
        the resource uri of a Faker API call

        This is an internal helper function that is used by Invoke-FakeRequest

        Conversion rules:
            - The order of the dictionary is kept, use an ordered dictionary for a predictable order
            - $null values are skipped
            - Names & values are url encoded, the leading underscore of Faker API parameters is kept
            - Dates are formatted as yyyy-MM-dd (the Y-m-d format of the Faker API)
            - Booleans are sent as lowercase true\false
            - Numbers are formatted with the invariant culture, so 10.35 is never sent as 10,35
            - Arrays, hashtables, & objects are not supported & throw an error

    .PARAMETER UriFilter
        Dictionary of query string parameters

    .EXAMPLE
        ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_quantity' = 5; '_locale' = 'fr_FR' })

        Returns '_quantity=5&_locale=fr_FR'

    .EXAMPLE
        ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_birthday_start' = [datetime]'2000-01-31'; 'full name' = 'name' })

        Returns '_birthday_start=2000-01-31&full%20name=name'

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/ConvertTo-FakeQueryString.html
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [System.Collections.IDictionary]$UriFilter
    )

    begin {}

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) { return '' }

        $Pairs = foreach ($Key in @($UriFilter.Keys)) {

            $Value = $UriFilter[$Key]
            if ($null -eq $Value) { continue }

            if ([string]::IsNullOrWhiteSpace("$Key")) {
                throw "A query string parameter name cannot be empty"
            }

            $Text = if ($Value -is [bool]) { $Value.ToString().ToLowerInvariant() }
                    elseif ($Value -is [System.Management.Automation.SwitchParameter]) { $Value.IsPresent.ToString().ToLowerInvariant() }
                    elseif ($Value -is [datetime]) { $Value.ToString('yyyy-MM-dd', [System.Globalization.CultureInfo]::InvariantCulture) }
                    elseif ($Value -is [string] -or $Value -is [char] -or $Value -is [ValueType]) { [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture) }
                    else { throw "The value of the query string parameter [ $Key ] must be a single value, a [ $($Value.GetType().FullName) ] is not supported" }

            "$([System.Uri]::EscapeDataString("$Key"))=$([System.Uri]::EscapeDataString($Text))"

        }

        return (@($Pairs) -join '&')

    }

    end {}

}
