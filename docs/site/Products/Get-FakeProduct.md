---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Products
HelpUri: https://celerium.github.io/Celerium.Fake/site/Products/Get-FakeProduct.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FakeProduct
---

# Get-FakeProduct

## SYNOPSIS

Generates randomized product records using the Faker API

## SYNTAX

### __AllParameterSets

```
Get-FakeProduct [[-Quantity] <int>] [[-Locale] <string>] [[-Seed] <int>] [[-PriceMin] <double>]
 [[-PriceMax] <double>] [[-Taxes] <double>] [[-CategoriesType] <string>] [[-CategoriesNumber] <int>]
 [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FakeProduct cmdlet invokes the GET method of the Faker API /products resource
& returns randomly generated products

Each product has the id, name, description, ean, upc, image, images, net_price, taxes,
price, categories, & tags properties

Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FakeProduct
```

Returns 10 products that use the en_US locale

### EXAMPLE 2

```powershell
Get-FakeProduct -Quantity 10 -Taxes 10 -CategoriesType 'string'
```

Returns 10 products with a 10 percent tax & categories that are strings

### EXAMPLE 3

```powershell
Get-FakeProduct -Quantity 5 -PriceMin 20.50 -PriceMax 99.99 -CategoriesNumber 2
```

Returns 5 products with a net price between 20.50 & 99.99 that each have 2 categories

## PARAMETERS

### -CategoriesNumber

The number of categories of each generated product

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 7
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -CategoriesType

The format of the categories of the generated products

The Faker API default is integer

Allowed values:
'integer', 'string', 'uuid'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 6
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Locale

The locale used to generate the product records, such as en_US or fr_FR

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

### -PriceMax

The maximum net price of the generated products, such as 10320.99

The Faker API does not use a maximum by default
PriceMax cannot be lower than PriceMin

```yaml
Type: System.Double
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

### -PriceMin

The minimum net price of the generated products, such as 10.35

The Faker API default is 0.01

```yaml
Type: System.Double
DefaultValue: 0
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

### -Quantity

The number of product records to generate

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

### -Taxes

The tax percentage used to calculate the price of the generated products, such as 10 or 10.5

The Faker API default is 22.
The Faker API does not limit the value, decimals,
negative values, & values above 100 are accepted

The Faker API ignores a value of 0 & uses the default, so 0 is sent as 0.0

```yaml
Type: System.Double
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

Endpoint : GET /api/v2/products


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Products/Get-FakeProduct.html)
- [](https://fakerapi.it/#docs)
