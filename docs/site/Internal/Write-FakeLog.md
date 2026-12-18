---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Write-FakeLog.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Write-FakeLog
---

# Write-FakeLog

## SYNOPSIS

Writes a Celerium.Fake log message

## SYNTAX

### __AllParameterSets

```
Write-FakeLog [-Message] <string> [-Level <string>] [-FunctionName <string>] [-Indent]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Write-FakeLog cmdlet writes a consistently formatted log message to the
verbose, debug, or warning stream

Messages are prefixed with the name of the calling function, such as
[ Get-FakePerson ] - Requesting [ 10 ] records

The verbose & debug preferences of the calling function are honored, so the
messages are shown when a public function is called with -Verbose or -Debug

This is an internal helper function that is used by all public functions

## EXAMPLES

### EXAMPLE 1

```powershell
Write-FakeLog -FunctionName 'Get-FakePerson' -Message "Generated [ 10 ] records for [ /persons ]"
```

Writes "[ Get-FakePerson ] - Generated [ 10 ] records for [ /persons ]" to the verbose stream

### EXAMPLE 2

```powershell
$LogSplat = @{ FunctionName = $MyInvocation.MyCommand.Name }
```
Write-FakeLog @LogSplat -Message "Query string [ _quantity=5 ]" -Indent

Writes an indented message to the verbose stream using a splatted function name

## PARAMETERS

### -FunctionName

The name of the calling function that is used as the message prefix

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

### -Indent

Indents the message, used for detail messages that belong to a previous message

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

### -Level

The stream the message is written to

Allowed values:
'Verbose', 'Debug', 'Warning'

Default value: Verbose

```yaml
Type: System.String
DefaultValue: Verbose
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

### -Message

The message to write

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A - This function does not use a Faker API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Write-FakeLog.html)
