---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Import-FakeModuleSettings.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-FakeModuleSettings
---

# Import-FakeModuleSettings

## SYNOPSIS

Imports the Celerium.Fake configuration settings to the current session

## SYNTAX

### __AllParameterSets

```
Import-FakeModuleSettings [[-FakeConfigPath] <string>] [[-FakeConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Import-FakeModuleSettings cmdlet imports the Faker API base URI stored in the
Celerium.Fake configuration file to the users current session & sets the user agent
that is sent with every request

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Fake

The FAKE_BASE_URI environment variable is also supported and takes
precedence over the value stored in the configuration file

When no base URI is found the default base URI (https://fakerapi.it/api/v2) is used

This function runs automatically when the module is imported

## EXAMPLES

### EXAMPLE 1

```powershell
Import-FakeModuleSettings
```

Validates that the configuration file created with the Export-FakeModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the Celerium.Fake configuration file is:
    $env:USERPROFILE\Celerium.Fake\config.psd1

### EXAMPLE 2

```powershell
Import-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -FakeConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-FakeModuleSettings cmdlet exists
then imports the stored data into the current users session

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

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Import-FakeModuleSettings.html)
