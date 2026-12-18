function Get-FakeCustomFieldType {
<#
    .SYNOPSIS
        Lists the documented Faker API custom field types

    .DESCRIPTION
        The Get-FakeCustomFieldType cmdlet lists the field types (providers) that are documented
        for the Faker API /custom resource, such as firstName, date, or country

        Each field type has the Name, Alias, & Example properties. The alias is the documented
        snake_case name of a field type, such as first_name for firstName

        The list is stored in the Resources folder of the module, no request is sent to the Faker API

        A field type is used as a value of the -Field parameter of Get-FakeCustomData
        The Faker API can support field types that are not listed

    .PARAMETER Name
        Filters the field types by name or alias, wildcards are supported

    .EXAMPLE
        Get-FakeCustomFieldType

        Lists every documented custom field type

    .EXAMPLE
        Get-FakeCustomFieldType -Name '*email*'

        Lists the email field types, such as email, freeEmail, & companyEmail

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeCustomFieldType.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name = '*'
    )

    begin {}

    process {

        $Reference = Import-PowerShellDataFile -Path (Get-FakeResourcePath -Name 'FakeApiReference.psd1')

        foreach ($FieldType in $Reference.CustomFieldTypes) {

            if ($FieldType.Name -like $Name -or ($FieldType.Alias -and $FieldType.Alias -like $Name)) {
                [PSCustomObject]@{
                    Name    = $FieldType.Name
                    Alias   = $FieldType.Alias
                    Example = $FieldType.Example
                }
            }

        }

    }

    end {}

}
