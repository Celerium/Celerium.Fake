---
document type: cmdlet
external help file: Celerium.Fake-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Fake/site/Internal/Invoke-FakeRequest.html
Locale: en-US
Module Name: Celerium.Fake
parent: GET
PlatyPS schema version: 2024-05-01
title: Invoke-FakeRequest
---

# Invoke-FakeRequest

## SYNOPSIS

Makes a request to the Faker API

## SYNTAX

### __AllParameterSets

```
Invoke-FakeRequest [-ResourceURI] <string> [[-UriFilter] <IDictionary>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Invoke-FakeRequest cmdlet sends a GET request to the Faker API & returns
the generated data

This is an internal function that is used by all public functions

The Faker API does not use authentication, every resource is a read-only GET request

Every Faker API response is wrapped in an object with the status, code, locale, seed,
total, & data properties.
By default only the data property is returned (the generated records),
use -Raw to return the full response

Requests that fail because of rate limiting (429) or a temporary server problem (502, 503, 504)
or a network error are retried up to 3 times.
The Faker API allows 60 requests per minute

An error is thrown when the response is empty, is not valid JSON, does not have an OK status
& a 200 code, or does not have a data property with an array of records

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-FakeRequest -ResourceURI '/persons' -UriFilter ([ordered]@{ _quantity = 5; _locale = 'fr_FR' })
```

Returns 5 generated persons that use the fr_FR locale

### EXAMPLE 2

```powershell
Invoke-FakeRequest -ResourceURI '/places' -Raw
```

Returns the full response of the /places resource, including the total & seed properties

## PARAMETERS

### -Raw

Returns the full Faker API response (status, code, locale, seed, total, & data) instead of only the data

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

### -ResourceURI

Defines the resource uri (url) path of the Faker API resource, such as /persons

The path is appended to the base URI defined by Add-FakeBaseURI

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -UriFilter

Dictionary of query string parameters to append to the resource uri, such as
_quantity, _locale, or the fields of the /custom resource

Use an ordered dictionary to control the order of the query string parameters

```yaml
Type: System.Collections.IDictionary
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /api/v2/{resource}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Fake/site/Internal/Invoke-FakeRequest.html)
- [](https://fakerapi.it/#docs)
