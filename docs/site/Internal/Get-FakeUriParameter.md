---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeUriParameter.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeUriParameter
---

# Get-FakeUriParameter

## SYNOPSIS

Gets the Faker API query string parameters from a public function

## SYNTAX

### __AllParameterSets

```
Get-FakeUriParameter [-BoundParameter] <IDictionary> [[-Exclude] <string[]>]
 [[-NameMap] <hashtable>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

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

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeUriParameter -BoundParameter $PSBoundParameters
```

Returns an ordered dictionary such as @{ _locale = 'fr_FR'; _quantity = 5 }

### EXAMPLE 2

```powershell
Get-FakeUriParameter -BoundParameter $PSBoundParameters -Exclude 'Field' -NameMap @{ ImageType = '_type' }
```

Returns the bound parameters except the Field parameter, ImageType is sent as _type

## PARAMETERS

### -BoundParameter

The $PSBoundParameters dictionary of the calling function

```yaml
Type: System.Collections.IDictionary
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Exclude

Names of parameters that are not Faker API query string parameters

```yaml
Type: System.String[]
DefaultValue: '@()'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NameMap

Hashtable that maps a PowerShell parameter name to a Faker API parameter name

Used when the Faker API name is not the snake_case version of the PowerShell name, such as ImageType = _type

```yaml
Type: System.Collections.Hashtable
DefaultValue: '@{}'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.Collections.Specialized.OrderedDictionary

{{ Fill in the Description }}

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeUriParameter.html)
