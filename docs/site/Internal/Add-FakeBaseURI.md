---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Add-FakeBaseURI.html
Locale: en-US
Module Name: Celerium.Fake
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-FakeBaseURI
---

# Add-FakeBaseURI

## SYNOPSIS

Sets the base URI for the Faker API connection

## SYNTAX

### __AllParameterSets

```
Add-FakeBaseURI [[-BaseURI] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-FakeBaseURI

## DESCRIPTION

The Add-FakeBaseURI cmdlet sets the base URI which is used
to construct the full URI for all Faker API calls

The base URI includes the version of the Faker API, by default https://fakerapi.it/api/v2 is used

Only the scheme, host, & path of the URL are kept, a trailing slash is removed

## EXAMPLES

### EXAMPLE 1

```powershell
Add-FakeBaseURI
```

The base URI will use https://fakerapi.it/api/v2

### EXAMPLE 2

```powershell
'https://faker.example.org/api/v2' | Add-FakeBaseURI
```

The base URI is passed in from the pipeline and will use https://faker.example.org/api/v2

## PARAMETERS

### -BaseURI

Sets the base URI for the Faker API connection

The URL must use https, a self hosted Faker API instance can be used

Default value: https://fakerapi.it/api/v2

```yaml
Type: System.String
DefaultValue: https://fakerapi.it/api/v2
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Add-FakeBaseURI.html)
- [](https://fakerapi.it/#base-url)
