---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Images
HelpUri: https://celerium.github.io/Celerium.Fake/site/Images/Get-FakeImage.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeImage
---

# Get-FakeImage

## SYNOPSIS

Generates randomized image records using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakeImage [[-Quantity] <int>] [[-Locale] <string>] [[-Seed] <int>] [[-ImageType] <string>]
 [[-Width] <int>] [[-Height] <int>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeImage cmdlet invokes the GET method of the Faker API /images resource
& returns randomly generated image information

Each image has the title, description, & url properties.
The url points to an
image of the requested size, the image itself is not downloaded

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeImage
```

Returns 10 images that are 640 x 480 pixels

### EXAMPLE 2

```powershell
Get-FakeImage -Quantity 5 -ImageType 'any' -Width 300 -Height 300
```

Returns 5 images that are 300 x 300 pixels

### EXAMPLE 3

```powershell
Get-FakeImage -Quantity 3 -ImageType 'pokemon'
```

Returns 3 Pokemon images

## PARAMETERS

### -Height

The height of the image in pixels

The Faker API default is 480

```yaml
Type: System.Int32
DefaultValue: 0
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

### -ImageType

The type of image, sent as the _type parameter

Allowed values:
'any', 'pokemon'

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

The locale used to generate the image records, such as en_US or fr_FR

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

The number of image records to generate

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

### -Width

The width of the image in pixels

The Faker API default is 640

```yaml
Type: System.Int32
DefaultValue: 0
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

Endpoint : GET /api/v2/images


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Images/Get-FakeImage.html)
- [](https://fakerapi.it/#docs)
