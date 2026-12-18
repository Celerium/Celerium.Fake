---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Persons
HelpUri: https://celerium.github.io/Celerium.Fake/site/Persons/Get-FakePerson.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakePerson
---

# Get-FakePerson

## SYNOPSIS

Generates randomized person records using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakePerson [[-Quantity] <int>] [[-Locale] <string>] [[-Seed] <int>] [[-Gender] <string>]
 [[-BirthdayStart] <datetime>] [[-BirthdayEnd] <datetime>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakePerson cmdlet invokes the GET method of the Faker API /persons resource
& returns randomly generated personal information

Each person has the id, firstname, lastname, email, phone, birthday, gender, address,
website, & image properties

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakePerson
```

Returns 10 persons that use the en_US locale

### EXAMPLE 2

```powershell
Get-FakePerson -Quantity 10 -Locale 'en_US' -Gender 'female'
```

Returns 10 female persons that use the en_US locale

### EXAMPLE 3

```powershell
Get-FakePerson -Quantity 5 -BirthdayStart '1990-01-01' -BirthdayEnd '1999-12-31'
```

Returns 5 persons that were born in the 1990s

## PARAMETERS

### -BirthdayEnd

The latest birthday of the generated persons, only the date is sent (yyyy-MM-dd)

The Faker API default is today
BirthdayEnd cannot be earlier than BirthdayStart

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 5
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -BirthdayStart

The earliest birthday of the generated persons, only the date is sent (yyyy-MM-dd)

The Faker API default is 90 years ago

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 4
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Gender

The gender of the generated persons

Allowed values:
'male', 'female', 'other'

```yaml
Type: System.String
DefaultValue: ''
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

The locale used to generate the person records, such as en_US or fr_FR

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

The number of person records to generate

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

Endpoint : GET /api/v2/persons


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Persons/Get-FakePerson.html)
- [](https://fakerapi.it/#docs)
