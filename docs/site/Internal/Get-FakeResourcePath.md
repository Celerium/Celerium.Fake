---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeResourcePath.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeResourcePath
---

# Get-FakeResourcePath

## SYNOPSIS

Gets the path of the Celerium.Fake Resources folder or of a file in it

## SYNTAX

### __AllParameterSets

```
Get-FakeResourcePath [[-Name] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeResourcePath cmdlet returns the full path of the Resources folder of the
Celerium.Fake module, or the full path of a file in the Resources folder

The path is based on the location the module was imported from, so it works for both the
source module & the built module without hard coded paths

This is an internal helper function

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeResourcePath
```

Returns the full path of the Resources folder

### EXAMPLE 2

```powershell
Get-FakeResourcePath -Name 'FakeApiReference.psd1'
```

Returns the full path of the FakeApiReference.psd1 file, an error is thrown when the file does not exist

## PARAMETERS

### -Name

The name of a file in the Resources folder

Only a file name can be used, paths such as ..\file.psd1 are not allowed

```yaml
Type: System.String
DefaultValue: ''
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

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeResourcePath.html)
