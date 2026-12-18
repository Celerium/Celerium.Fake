---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Reference
HelpUri: https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeLocale.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeLocale
---

# Get-FakeLocale

## SYNOPSIS

Lists the documented Faker API locales

## SYNTAX

### __AllParameterSets

```
Get-FakeLocale [[-Name] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeLocale cmdlet lists the locales that are documented by the Faker API,
such as en_US, fr_FR, or it_IT

The list is stored in the Resources folder of the module, no request is sent to the Faker API

A locale is used with the -Locale parameter of every Get-Fake* function that generates data
The Faker API can support locales that are not listed & ignores an unknown locale (en_US is used)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeLocale
```

Lists every documented locale

### EXAMPLE 2

```powershell
Get-FakeLocale -Name 'fr_*'
```

Lists the French locales, such as fr_BE, fr_CA, fr_CH, & fr_FR

## PARAMETERS

### -Name

Filters the locales by name, wildcards are supported

```yaml
Type: System.String
DefaultValue: '*'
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.String

{{ Fill in the Description }}

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeLocale.html)
- [](https://fakerapi.it/#params_locale)
