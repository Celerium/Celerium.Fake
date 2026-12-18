---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Export-FakeModuleSettings.html
Locale: en-US
Module Name: Celerium.Fake
parent: PUT
PlatyPS schema version: 2024-05-01
title: Export-FakeModuleSettings
---

# Export-FakeModuleSettings

## SYNOPSIS

Exports the Faker API base URI to a configuration file

## SYNTAX

### __AllParameterSets

```
Export-FakeModuleSettings [[-FakeConfigPath] <string>] [[-FakeConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Export-FakeModuleSettings cmdlet exports the Faker API base URI to a configuration file
so that it is loaded automatically when the module is imported

The Faker API does not use authentication, no API key or other secret is stored

## EXAMPLES

### EXAMPLE 1

```powershell
Export-FakeModuleSettings
```

Validates that the base URI is set then exports its value
to the current user's Celerium.Fake configuration file located at:
    $env:USERPROFILE\Celerium.Fake\config.psd1

### EXAMPLE 2

```powershell
Export-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -FakeConfigFile MyConfig.psd1
```

Validates that the base URI is set then exports its value
to the current user's Celerium.Fake configuration file located at:
    C:\Celerium.Fake\MyConfig.psd1

## PARAMETERS

### -FakeConfigFile

Define the name of the Celerium.Fake configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases:
- FakeConfFile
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

### -FakeConfigPath

Define the location to store the Celerium.Fake configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Fake

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Fake"}else{".Celerium.Fake"}) )
SupportsWildcards: false
Aliases:
- FakeConfPath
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

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Export-FakeModuleSettings.html)
