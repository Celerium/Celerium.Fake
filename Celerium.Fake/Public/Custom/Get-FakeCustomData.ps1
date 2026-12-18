function Get-FakeCustomData {
<#
    .SYNOPSIS
        Generates randomized records with custom fields using the Faker API

    .DESCRIPTION
        The Get-FakeCustomData cmdlet invokes the GET method of the Faker API /custom resource
        & returns randomly generated records that only have the requested fields

        Each field is a name & a Faker API field type (provider), such as
        @{ name = 'firstName'; birthday = 'date' }. Every field name is sent as a query string
        parameter with its field type as the value & every generated record has a property for each field

        Run Get-FakeCustomFieldType to list the documented field types, other field types supported
        by the Faker API can also be used. The Faker API returns null for an unknown field type &
        can return a 500 error for some unknown field types

        Field names are validated before the request is sent:
            - A field name cannot start with an underscore, those names are reserved for Faker API parameters
            - A field name cannot contain whitespace, a period, or square brackets, the Faker API changes or rejects them

        Field types are validated before the request is sent:
            - A field type must start with a letter & can only contain letters, numbers, & underscores

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Field
        A dictionary of field names & Faker API field types

        Use an ordered dictionary, such as [ordered]@{ name = 'firstName'; surname = 'lastName' },
        to keep the order of the fields in the generated records

    .PARAMETER Quantity
        The number of records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeCustomData -Field ([ordered]@{ name = 'firstName'; surname = 'lastName'; from = 'country'; birthday = 'date'; vatId = 'vat' })

        Returns 10 records with the name, surname, from, birthday, & vatId properties in that order

    .EXAMPLE
        Get-FakeCustomData -Field @{ login = 'userName'; mail = 'freeEmail'; ip = 'ip' } -Quantity 100 -Locale 'de_DE'

        Returns 100 records with a user name, a free email address, & an IP address that use the de_DE locale

    .EXAMPLE
        Get-FakeCustomData -Field ([ordered]@{ row = 'counter'; pokemon = 'pokemon' }) -Quantity 5 -Seed 1

        Returns 5 numbered records with a Pokemon name, the same records are returned every time the seed 1 is used

    .NOTES
        Endpoint : GET /api/v2/custom

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Custom/Get-FakeCustomData.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [System.Collections.IDictionary]$Field,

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
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

        $KnownTypes     = @(Get-FakeCustomFieldType | ForEach-Object { $_.Name; $_.Alias } | Where-Object { $_ })

    }

    process {

        if ($Field.Count -eq 0) {
            throw "At least one field is required, such as -Field @{ name = 'firstName' }"
        }

        $UriFilter = Get-FakeUriParameter -BoundParameter $PSBoundParameters -Exclude 'Field'

        foreach ($Name in @($Field.Keys)) {

            $FieldName = "$Name"
            $FieldType = "$($Field[$Name])"

            if ([string]::IsNullOrWhiteSpace($FieldName)) {
                throw "A field name cannot be empty"
            }
            if ($FieldName.StartsWith('_')) {
                throw "The field name [ $FieldName ] is not valid, a field name cannot start with an underscore because those names are reserved for Faker API parameters"
            }
            if ($FieldName -match '[\s\.\[\]]') {
                throw "The field name [ $FieldName ] is not valid, a field name cannot contain whitespace, a period, or square brackets"
            }
            if ($FieldType -notmatch '^[A-Za-z][A-Za-z0-9_]*$') {
                throw "The field type [ $FieldType ] of the field [ $FieldName ] is not valid, a field type must start with a letter & can only contain letters, numbers, & underscores"
            }

            if ($KnownTypes -notcontains $FieldType) {
                Write-FakeLog @LogSplat -Message "The field type [ $FieldType ] of the field [ $FieldName ] is not a documented field type, the Faker API returns null for an unsupported field type" -Indent
            }

            $UriFilter[$FieldName] = $FieldType

        }

        $InvokeParams = @{
            ResourceURI = '/custom'
            UriFilter   = $UriFilter
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with [ $($Field.Count) ] custom fields with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
