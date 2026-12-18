---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Fake/site/Users/Get-FakeUser.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeUser
---

# Get-FakeUser

## SYNOPSIS

Generates randomized user records using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakeUser [[-Quantity] <int>] [[-Locale] <string>] [[-Seed] <int>] [[-Gender] <string>] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeUser cmdlet invokes the GET method of the Faker API /users resource
& returns randomly generated user account information

Each user has the id, uuid, firstname, lastname, username, password, email, ip,
macAddress, website, & image properties

The generated passwords are random test data & are not secrets

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeUser
```

Returns 10 users that use the en_US locale

### EXAMPLE 2

```powershell
Get-FakeUser -Quantity 100 -Gender 'male'
```

Returns 100 male users

## PARAMETERS

### -Gender

The gender of the generated users

Allowed values:
'male', 'female'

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

The locale used to generate the user records, such as en_US or fr_FR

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

The number of user records to generate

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

Endpoint : GET /api/v2/users


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Users/Get-FakeUser.html)
- [](https://fakerapi.it/#docs)
