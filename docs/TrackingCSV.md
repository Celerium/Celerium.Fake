---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below

[Tracking CSV](https://github.com/Celerium/Celerium.Fake/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Internal||GET|ConvertTo-FakeQueryString|N/A|Yes|Local helper|
|Internal||GET|Get-FakeUriParameter|N/A|Yes|Local helper|
|Internal|/api/v2/{resource}|GET|Invoke-FakeRequest|N/A|Yes|Used by every public function|
|Internal||PUT|Add-FakeBaseURI|N/A|Yes|Local helper|
|Internal||GET|Get-FakeBaseURI|N/A|Yes|Local helper|
|Internal||DELETE|Remove-FakeBaseURI|N/A|Yes|Local helper|
|Internal||GET|Write-FakeLog|N/A|Yes|Local helper|
|Internal||PUT|Export-FakeModuleSettings|N/A|Yes|Local helper|
|Internal||GET|Get-FakeModuleSettings|N/A|Yes|Local helper|
|Internal||GET|Import-FakeModuleSettings|N/A|Yes|Local helper|
|Internal||DELETE|Remove-FakeModuleSettings|N/A|Yes|Local helper|
|Internal||GET|Get-FakeResourcePath|N/A|Yes|Local helper|
|Addresses|/api/v2/addresses|GET|Get-FakeAddress|Yes|Yes|_quantity; _locale; _seed; _country_code|
|Books|/api/v2/books|GET|Get-FakeBook|Yes|Yes|_quantity; _locale; _seed|
|Companies|/api/v2/companies|GET|Get-FakeCompany|Yes|Yes|_quantity; _locale; _seed|
|CreditCards|/api/v2/creditCards|GET|Get-FakeCreditCard|Yes|Yes|_quantity; _locale; _seed; v1 used /credit_cards|
|Custom|/api/v2/custom|GET|Get-FakeCustomData|Yes|Yes|_quantity; _locale; _seed; field=fieldType|
|Images|/api/v2/images|GET|Get-FakeImage|Yes|Yes|_quantity; _locale; _seed; _type; _width; _height|
|Persons|/api/v2/persons|GET|Get-FakePerson|Yes|Yes|_quantity; _locale; _seed; _gender; _birthday_start; _birthday_end|
|Places|/api/v2/places|GET|Get-FakePlace|Yes|Yes|_quantity; _locale; _seed|
|Products|/api/v2/products|GET|Get-FakeProduct|Yes|Yes|_quantity; _locale; _seed; _price_min; _price_max; _taxes; _categories_type; _categories_number|
|Texts|/api/v2/texts|GET|Get-FakeText|Yes|Yes|_quantity; _locale; _seed; _characters|
|Users|/api/v2/users|GET|Get-FakeUser|Yes|Yes|_quantity; _locale; _seed; _gender|
|Reference||GET|Get-FakeCustomFieldType|Yes|Yes|Local - reads Resources/FakeApiReference.psd1|
|Reference||GET|Get-FakeLocale|Yes|Yes|Local - reads Resources/FakeApiReference.psd1|
