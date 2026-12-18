---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Texts
HelpUri: https://celerium.github.io/Celerium.Fake/site/Texts/Get-FakeText.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeText
---

# Get-FakeText

## SYNOPSIS

Generates randomized text records using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakeText [[-Quantity] <int>] [[-Locale] <string>] [[-Seed] <int>] [[-Characters] <int>] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeText cmdlet invokes the GET method of the Faker API /texts resource
& returns randomly generated text content

Each text has the title, author, genre, & content properties

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeText
```

Returns 10 texts with up to 200 characters of content

### EXAMPLE 2

```powershell
Get-FakeText -Quantity 3 -Locale 'it_IT' -Characters 250
```

Returns 3 texts that use the it_IT locale with up to 250 characters of content

## PARAMETERS

### -Characters

The maximum number of characters of the content of each text

The Faker API default is 200

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Locale

The locale used to generate the text records, such as en_US or it_IT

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

The number of text records to generate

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

Endpoint : GET /api/v2/texts


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Texts/Get-FakeText.html)
- [](https://fakerapi.it/#docs)
