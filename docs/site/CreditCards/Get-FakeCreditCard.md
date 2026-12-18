---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: CreditCards
HelpUri: https://celerium.github.io/Celerium.Fake/site/CreditCards/Get-FakeCreditCard.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeCreditCard
---

# Get-FakeCreditCard

## SYNOPSIS

Generates randomized credit card records using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakeCreditCard [[-Quantity] <int>] [[-Locale] <string>] [[-Seed] <int>] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeCreditCard cmdlet invokes the GET method of the Faker API /creditCards resource
& returns randomly generated credit cards

Each credit card has the type, number, expiration, & owner properties

The generated data is fake & is only meant for testing, it cannot be used for payments

Version 2 of the Faker API uses the /creditCards path, the /credit_cards path of version 1 returns a 404 error

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeCreditCard
```

Returns 10 credit cards that use the en_US locale

### EXAMPLE 2

```powershell
Get-FakeCreditCard -Quantity 100 -Locale 'en_GB'
```

Returns 100 credit cards that use the en_GB locale

## PARAMETERS

### -Locale

The locale used to generate the credit card records, such as en_US or fr_FR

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

The number of credit card records to generate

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

Endpoint : GET /api/v2/creditCards


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/CreditCards/Get-FakeCreditCard.html)
- [](https://fakerapi.it/#docs)
