---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Reference
HelpUri: https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeCustomFieldType.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeCustomFieldType
---

# Get-FakeCustomFieldType

## SYNOPSIS

Lists the documented Faker API custom field types

## SYNTAX

### __AllParameterSets

```
Get-FakeCustomFieldType [[-Name] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeCustomFieldType cmdlet lists the field types (providers) that are documented
for the Faker API /custom resource, such as firstName, date, or country

Each field type has the Name, Alias, & Example properties.
The alias is the documented
snake_case name of a field type, such as first_name for firstName

The list is stored in the Resources folder of the module, no request is sent to the Faker API

A field type is used as a value of the -Field parameter of Get-FakeCustomData
The Faker API can support field types that are not listed

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeCustomFieldType
```

Lists every documented custom field type

### EXAMPLE 2

```powershell
Get-FakeCustomFieldType -Name '*email*'
```

Lists the email field types, such as email, freeEmail, & companyEmail

## PARAMETERS

### -Name

Filters the field types by name or alias, wildcards are supported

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

### System.Management.Automation.PSObject

{{ Fill in the Description }}

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeCustomFieldType.html)
- [](https://fakerapi.it/#docs)
