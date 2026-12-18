---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/ConvertTo-FakeQueryString.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: ConvertTo-FakeQueryString
---

# ConvertTo-FakeQueryString

## SYNOPSIS

Converts uri filter parameters into a query string

## SYNTAX

### __AllParameterSets

```
ConvertTo-FakeQueryString [[-UriFilter] <IDictionary>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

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

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_quantity' = 5; '_locale' = 'fr_FR' })
```

Returns '_quantity=5&_locale=fr_FR'

### EXAMPLE 2

```powershell
ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_birthday_start' = [datetime]'2000-01-31'; 'full name' = 'name' })
```

Returns '_birthday_start=2000-01-31&full%20name=name'

## PARAMETERS

### -UriFilter

Dictionary of query string parameters

```yaml
Type: System.Collections.IDictionary
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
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

### System.Collections.IDictionary

{{ Fill in the Description }}

## OUTPUTS

### System.String

{{ Fill in the Description }}

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Internal/ConvertTo-FakeQueryString.html)
