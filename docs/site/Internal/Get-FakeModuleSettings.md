---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeModuleSettings.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeModuleSettings
---

# Get-FakeModuleSettings

## SYNOPSIS

Gets the saved Celerium.Fake configuration settings

## SYNTAX

### __AllParameterSets

```
Get-FakeModuleSettings [[-FakeConfigPath] <string>] [[-FakeConfigFile] <string>] [-OpenConfigFile]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeModuleSettings cmdlet gets the saved Celerium.Fake configuration settings
from the local system

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Fake

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeModuleSettings
```

Gets the contents of the configuration file that was created with the
Export-FakeModuleSettings cmdlet

The default location of the Celerium.Fake configuration file is:
    $env:USERPROFILE\Celerium.Fake\config.psd1

### EXAMPLE 2

```powershell
Get-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -FakeConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file from the defined location in the default editor

The location of the Celerium.Fake configuration file in this example is:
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

Define the location of the Celerium.Fake configuration file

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

### -OpenConfigFile

Opens the Celerium.Fake configuration file

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases:
- OpenConfFile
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

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeModuleSettings.html)
