<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.Fake/refs/heads/main/.github/images/PoSHGallery_Celerium.Fake.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.Fake_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Fake/)
- :book: The Faker API documentation can be found at [fakerapi.it](https://fakerapi.it/#docs)

Every example in this folder only uses read-only (GET) requests to the Faker API, which does not need an API key.

|Script                                                                  |Description                                                                                               |
|------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------|
|[Invoke-FakeTestDataExample.ps1](Invoke-FakeTestDataExample.ps1)        |Creates related companies, employees (custom data), & products & optionally saves them as CSV files        |

```posh
.\Invoke-FakeTestDataExample.ps1 -Verbose

.\Invoke-FakeTestDataExample.ps1 -CompanyCount 3 -EmployeeCount 50 -Locale 'de_DE' -Seed 42 -Path .\TestData
```

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.Fake](https://github.com/Celerium/Celerium.Fake) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>