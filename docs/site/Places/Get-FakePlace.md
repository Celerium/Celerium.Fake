---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Places
HelpUri: https://celerium.github.io/Celerium.Fake/site/Places/Get-FakePlace.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakePlace
---

# Get-FakePlace

## SYNOPSIS

Generates randomized geographical place records using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakePlace [[-Quantity] <int>] [[-Locale] <string>] [[-Seed] <int>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakePlace cmdlet invokes the GET method of the Faker API /places resource
& returns randomly generated geographical places

Each place has the latitude & longitude properties

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakePlace
```

Returns 10 places

### EXAMPLE 2

```powershell
Get-FakePlace -Quantity 100 -Seed 42
```

Returns 100 places, the same places are returned every time the seed 42 is used

## PARAMETERS

### -Locale

The locale used to generate the place records, such as en_US or fr_FR

The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
The locale is case sensitive, run Get-FakeLocale to list the documented locales

```yaml
Type: System.String
DefaultValue: ''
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

### -Quantity

The number of place records to generate

The Faker API default is 10, the minimum is 1 & the maximum is 1000

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Raw

Returns the full Faker API response (status, code, locale, seed, total, & data)
instead of only the generated records

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Seed

A seed for the random generator

The same request with the same seed always returns the same records

```yaml
Type: System.Int32
DefaultValue: 0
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

### System.Management.Automation.PSObject

{{ Fill in the Description }}

## NOTES

Endpoint : GET /api/v2/places


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Places/Get-FakePlace.html)
- [](https://fakerapi.it/#docs)
