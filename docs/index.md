---
Module Name: Celerium.Fake
online version: https://github.com/Celerium/Celerium.Fake
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.Fake/refs/heads/main/.github/images/PoSHGallery_Celerium.Fake.png" alt="Celerium.Fake" width="200"></a>
  <br>
  Celerium.Fake
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://celerium.org">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.Fake/refs/heads/main/.github/images/PoSHGitHub_Celerium.Fake.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.Fake" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Fake/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Fake/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/celerium" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-blue.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>

## About The Project

The [Celerium.Fake](https://www.powershellgallery.com/packages/Celerium.Fake) PowerShell wrapper generates realistic, randomized sample data with the free [Faker API](https://fakerapi.it), such as persons, users, addresses, companies, products, books, credit cards, images, places, texts, & custom records. It is useful for test data, demos, load tests, & mock databases.

- :book: **Celerium.Fake** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Fake/)
- :book: The Faker API documentation can be found at [fakerapi.it](https://fakerapi.it/#docs) & its source in the [faker-api](https://github.com/pietrantonio91/faker-api) repository

The Faker API does **not** use authentication. No API key or registration is required, every resource is a read-only `GET` request.

In order to maintain PowerShell best practices, only approved verbs are used and PowerShell's `verb-noun` nomenclature is respected. Each noun is prefixed with `Fake` in an attempt to prevent naming problems.

For example, one might access the `/persons` resource by running the following PowerShell command:

```posh
Get-FakePerson
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.Fake) with the following command:

```posh
Install-PSResource -Name Celerium.Fake -Repository PSGallery

# Or with PowerShellGet
Install-Module -Name Celerium.Fake
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium.Fake/blob/main/.github/workflows/ci.yml).
- :information_source: For offline installations, download `Celerium.Fake-<version>.zip` from the [GitHub releases](https://github.com/Celerium/Celerium.Fake/releases) & extract the `Celerium.Fake` folder into a folder of `$env:PSModulePath`, such as `C:\Program Files\WindowsPowerShell\Modules`.

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.Fake`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-FakePerson
Get-Help Get-FakePerson -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

No setup is required. When the module is imported the Faker API base URI `https://fakerapi.it/api/v2` is used.

- [**optional**] Run `Add-FakeBaseURI -BaseURI 'https://faker.example.org/api/v2'` to use a self hosted Faker API instance (only `https` is supported)
- [**optional**] Run `Export-FakeModuleSettings` to save the base URI to `%UserProfile%\Celerium.Fake\config.psd1` (`~/.Celerium.Fake/config.psd1` on Linux & macOS). It is loaded automatically the next time the module is imported
- [**optional**] The `FAKE_BASE_URI` environment variable is loaded when the module is imported & takes precedence over the configuration file

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Generating data is as simple as running a `Get-Fake*` function. The generated records are returned as PowerShell objects.

```posh
# 10 persons (the Faker API default)
Get-FakePerson

# 25 female persons with French names that were born in the 1990s
Get-FakePerson -Quantity 25 -Locale 'fr_FR' -Gender 'female' -BirthdayStart '1990-01-01' -BirthdayEnd '1999-12-31'

# Products with a 10 percent tax & categories that are strings
Get-FakeProduct -Quantity 10 -Taxes 10 -CategoriesType 'string'

# Image information (the url points to a 300 x 200 image)
Get-FakeImage -Quantity 5 -ImageType 'any' -Width 300 -Height 200

# The same records are returned every time the same seed is used
Get-FakeUser -Quantity 5 -Seed 12345

# The full response, including the status, locale, seed, & total
Get-FakeAddress -Quantity 2 -CountryCode 'FR' -Raw

# Save 1000 users to a CSV file
Get-FakeUser -Quantity 1000 | Export-Csv -Path .\Users.csv -NoTypeInformation
```

### Custom data

`Get-FakeCustomData` uses the `/custom` resource, which returns records that only have the fields you request. Each field is a name & a Faker API field type. Use an ordered dictionary to keep the order of the fields:

```posh
Get-FakeCustomData -Quantity 100 -Field ([ordered]@{
    name     = 'firstName'
    surname  = 'lastName'
    from     = 'country'
    birthday = 'date'
    vatId    = 'vat'
})

# List the documented field types (no request is sent)
Get-FakeCustomFieldType
Get-FakeCustomFieldType -Name '*email*'
```

- Any field type supported by the Faker API can be used, `Get-FakeCustomFieldType` only lists the documented field types. The Faker API returns `null` for an unknown field type
- A field name cannot start with an underscore (reserved for Faker API parameters) or contain whitespace, a period, or square brackets (the Faker API changes or rejects them)

### Supported functions

Every Faker API v2 resource has a function. Every resource accepts `-Quantity` (1 - 1000, default 10), `-Locale` (default `en_US`), `-Seed`, & `-Raw`. Only the parameters that are used are sent to the Faker API.

|Function               |Faker API resource       |Resource specific parameters                                                               |
|-----------------------|-------------------------|-------------------------------------------------------------------------------------------|
|Get-FakeAddress        |GET /api/v2/addresses    |`-CountryCode` (`_country_code`)                                                           |
|Get-FakeBook           |GET /api/v2/books        |                                                                                           |
|Get-FakeCompany        |GET /api/v2/companies    |                                                                                           |
|Get-FakeCreditCard     |GET /api/v2/creditCards  |                                                                                           |
|Get-FakeCustomData     |GET /api/v2/custom       |`-Field` (field name = field type)                                                         |
|Get-FakeImage          |GET /api/v2/images       |`-ImageType` (`_type`), `-Width` (`_width`), `-Height` (`_height`)                         |
|Get-FakePerson         |GET /api/v2/persons      |`-Gender` (`_gender`), `-BirthdayStart` (`_birthday_start`), `-BirthdayEnd` (`_birthday_end`)|
|Get-FakePlace          |GET /api/v2/places       |                                                                                           |
|Get-FakeProduct        |GET /api/v2/products     |`-PriceMin`, `-PriceMax`, `-Taxes`, `-CategoriesType`, `-CategoriesNumber`                 |
|Get-FakeText           |GET /api/v2/texts        |`-Characters` (`_characters`)                                                              |
|Get-FakeUser           |GET /api/v2/users        |`-Gender` (`_gender`)                                                                      |
|Get-FakeLocale         |None (local reference)   |Lists the documented locales                                                               |
|Get-FakeCustomFieldType|None (local reference)   |Lists the documented custom field types                                                    |

Every function & resource is also tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.Fake/blob/main/docs/endpoints.csv) file.

### Notes

- The `-Locale` parameter is case sensitive (`fr_FR`) & tab completion shows the documented locales (`Get-FakeLocale`). The Faker API ignores an unknown locale & uses `en_US` instead
- The Faker API ignores invalid values instead of returning an error, so every parameter is validated before a request is sent
- The Faker API allows 60 requests per minute. Rate limited (429) & temporarily unavailable (502, 503, 504) requests are retried up to 3 times
- Version 2 of the Faker API uses the `/creditCards` resource (the `/credit_cards` resource of version 1 returns a 404 error)
- Use `-Verbose` to see the requested URL, the last request is also stored in the `$Invoke_FakeRequest_Parameters` variable
- Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.Fake/tree/main/examples) folder of this repository

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium.Fake/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium.Fake/tree/main/.github/workflows). Always run the build scripts with their path, such as `./build/Publish-CeleriumModule.ps1`, because PowerShellGet has commands with similar names.

|Script                             |Description                                                                                                          |
|-----------------------------------|---------------------------------------------------------------------------------------------------------------------|
|Install-Prerequisites.ps1          |Installs the latest ModuleBuilder, Pester, PSScriptAnalyzer, Microsoft.PowerShell.PlatyPS, & Microsoft.PowerShell.PSResourceGet|
|New-Command.ps1                    |Scaffolds a new public or private function with its help & manifest entries                                            |
|Invoke-ModuleBuild.ps1             |Builds the module into `build/Celerium.Fake/<version>` (the manifest, a single `.psm1` file, & the `Resources` folder, not committed)|
|Invoke-PesterTests.ps1             |Runs the Pester tests against the source or built module                                                             |
|Invoke-HelpContent.ps1             |Regenerates the GitHub pages documentation in `docs` with Microsoft.PowerShell.PlatyPS (calls Update-HelpContent.ps1)|
|Update-HelpContent.ps1             |Creates the markdown help, the GitHub pages structure, & the external help                                          |
|Publish-CeleriumModule.ps1         |`-Target Zip` creates the release ZIP archive, `-Target Package` creates the NuGet package & publishes it to the PowerShell Gallery|
|Update-CeleriumModuleManifest.ps1  |(Optional) Synchronizes `NestedModules`, `FunctionsToExport`, & `AliasesToExport` of the manifest with the source functions|

```posh
./build/Install-Prerequisites.ps1
./build/Update-CeleriumModuleManifest.ps1
./build/Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget notBuilt
./build/Invoke-ModuleBuild.ps1 -Version 1.0.0
./build/Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget built
./build/Invoke-HelpContent.ps1
./build/Publish-CeleriumModule.ps1 -Target Zip
./build/Publish-CeleriumModule.ps1 -Target Package -SkipPublish
```

The unit tests mock every Faker API request. The **live tests** make about 8 real requests to the Faker API & are excluded unless the `Live` tag is included:

```posh
./build/Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget built -IncludeTag Live -ExcludeTag Online
```

### Releases

Celerium.Fake is published to the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.Fake) by the [Release workflow](https://github.com/Celerium/Celerium.Fake/blob/main/.github/workflows/release.yml) when a version tag (such as `v1.0.0`, which must match the manifest version) is pushed or when the workflow is run manually. A push to `main` runs the workflow as a dry run.

- The workflow builds & tests the module, publishes the NuGet package with `Publish-PSResource`, & attaches the ZIP archive to the GitHub release for offline installations. The [ChangeLog workflow](https://github.com/Celerium/Celerium.Fake/blob/main/.github/workflows/changelog.yml) then adds the release notes to [CHANGELOG.md](https://github.com/Celerium/Celerium.Fake/blob/main/CHANGELOG.md)
- A manual run is a dry run by default, it creates the ZIP archive & the NuGet package & uploads them as workflow artifacts without publishing anything
- The PowerShell Gallery API key is read from the `PSGALLERY_API_KEY` repository secret (environment variable), it is never written to a file or a log

<p align="right">(<a href="#readme-top">back to top</a>)</p>
---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.Fake/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.Fake/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.Fake/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium.Fake/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.Fake/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.Fake/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.Fake?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.Fake/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.Fake?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.Fake

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.Fake?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.Fake

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.Fake?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.Fake

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.Fake?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.Fake

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.Fake?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.Fake/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.Fake?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.Fake/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.Fake?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.Fake/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.Fake?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.Fake/issues
