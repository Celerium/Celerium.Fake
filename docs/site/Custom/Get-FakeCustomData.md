---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Custom
HelpUri: https://celerium.github.io/Celerium.Fake/site/Custom/Get-FakeCustomData.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeCustomData
---

# Get-FakeCustomData

## SYNOPSIS

Generates randomized records with custom fields using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakeCustomData [-Field] <IDictionary> [-Quantity <int>] [-Locale <string>] [-Seed <int>] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeCustomData cmdlet invokes the GET method of the Faker API /custom resource
& returns randomly generated records that only have the requested fields

Each field is a name & a Faker API field type (provider), such as
@{ name = 'firstName'; birthday = 'date' }.
Every field name is sent as a query string
parameter with its field type as the value & every generated record has a property for each field

Run Get-FakeCustomFieldType to list the documented field types, other field types supported
by the Faker API can also be used.
The Faker API returns null for an unknown field type &
can return a 500 error for some unknown field types

Field names are validated before the request is sent:
    - A field name cannot start with an underscore, those names are reserved for Faker API parameters
    - A field name cannot contain whitespace, a period, or square brackets, the Faker API changes or rejects them

Field types are validated before the request is sent:
    - A field type must start with a letter & can only contain letters, numbers, & underscores

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeCustomData -Field ([ordered]@{ name = 'firstName'; surname = 'lastName'; from = 'country'; birthday = 'date'; vatId = 'vat' })
```

Returns 10 records with the name, surname, from, birthday, & vatId properties in that order

### EXAMPLE 2

```powershell
Get-FakeCustomData -Field @{ login = 'userName'; mail = 'freeEmail'; ip = 'ip' } -Quantity 100 -Locale 'de_DE'
```

Returns 100 records with a user name, a free email address, & an IP address that use the de_DE locale

### EXAMPLE 3

```powershell
Get-FakeCustomData -Field ([ordered]@{ row = 'counter'; pokemon = 'pokemon' }) -Quantity 5 -Seed 1
```

Returns 5 numbered records with a Pokemon name, the same records are returned every time the seed 1 is used

## PARAMETERS

### -Field

A dictionary of field names & Faker API field types

Use an ordered dictionary, such as [ordered]@{ name = 'firstName'; surname = 'lastName' },
to keep the order of the fields in the generated records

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

### -Locale

The locale used to generate the records, such as en_US or fr_FR

The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
The locale is case sensitive, run Get-FakeLocale to list the documented locales

```yaml
Type: System.String
DefaultValue: ''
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

### -Quantity

The number of records to generate

The Faker API default is 10, the minimum is 1 & the maximum is 1000

```yaml
Type: System.Int32
DefaultValue: 0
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
  Position: Named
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

Endpoint : GET /api/v2/custom


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Custom/Get-FakeCustomData.html)
- [](https://fakerapi.it/#docs)
