---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Remove-FakeModuleSettings.html
Locale: en-US
Module Name: Celerium.Fake
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-FakeModuleSettings
---

# Remove-FakeModuleSettings

## SYNOPSIS

Removes the stored Celerium.Fake configuration folder

## SYNTAX

### __AllParameterSets

```
Remove-FakeModuleSettings [[-FakeConfigPath] <string>] [-AndVariables] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-FakeModuleSettings cmdlet removes the Celerium.Fake configuration folder and its files
This cmdlet also has the option to remove the Celerium.Fake base URI variable as well

By default configuration files are stored in the following location and will be removed:
    $env:USERPROFILE\Celerium.Fake

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-FakeModuleSettings
```

Checks to see if the default configuration folder exists and removes it if it does

The default location of the Celerium.Fake configuration folder is:
    $env:USERPROFILE\Celerium.Fake

### EXAMPLE 2

```powershell
Remove-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -AndVariables
```

Checks to see if the defined configuration folder exists and removes it if it does
If the base URI variable exists then it is removed as well

The location of the Celerium.Fake configuration folder in this example is:
    C:\Celerium.Fake

## PARAMETERS

### -AndVariables

Define if the Celerium.Fake base URI variable should be removed as well

By default the variable is not removed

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

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -FakeConfigPath

Define the location of the Celerium.Fake configuration folder

By default the configuration folder is located at:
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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Remove-FakeModuleSettings.html)
