<#
.SYNOPSIS
    Creates a related set of sample data with the Celerium.Fake module

.DESCRIPTION
    The Invoke-FakeTestDataExample script uses the Celerium.Fake module to create a small,
    related set of sample data that can be used to fill a test database or a demo

        - Companies     - Get-FakeCompany (GET /api/v2/companies)
        - Employees     - Get-FakeCustomData (GET /api/v2/custom), each employee is assigned to a company
        - Products      - Get-FakeProduct (GET /api/v2/products)

    The data is returned as an object with the Companies, Employees, & Products properties &
    can optionally be saved as CSV files. The script makes 3 requests to the Faker API

    When a seed is used the same data is returned every time

.PARAMETER CompanyCount
    The number of companies to create

    Default value: 5

.PARAMETER EmployeeCount
    The number of employees to create, every employee is assigned to a random company

    Default value: 25

.PARAMETER ProductCount
    The number of products to create

    Default value: 10

.PARAMETER Locale
    The locale used to generate the data, such as en_US or fr_FR

    Default value: en_US

.PARAMETER Seed
    A seed for the random generator of the Faker API, the same seed always returns the same data

.PARAMETER Path
    A folder to save the Companies.csv, Employees.csv, & Products.csv files to

    When no folder is defined nothing is saved

.EXAMPLE
    .\Invoke-FakeTestDataExample.ps1

    Returns 5 companies, 25 employees, & 10 products that use the en_US locale

.EXAMPLE
    .\Invoke-FakeTestDataExample.ps1 -CompanyCount 3 -EmployeeCount 50 -Locale 'de_DE' -Seed 42 -Path .\TestData -Verbose

    Saves 3 companies, 50 employees, & 10 products that use the de_DE locale to CSV files in the TestData folder,
    the same data is created every time the seed 42 is used

.NOTES
    Endpoint : GET /api/v2/companies
    Endpoint : GET /api/v2/custom
    Endpoint : GET /api/v2/products

.LINK
    https://celerium.github.io/Celerium.Fake/

.LINK
    https://fakerapi.it/#docs
#>

#Requires -Version 5.1
#Requires -Modules Celerium.Fake

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 1000)]
    [int]$CompanyCount = 5,

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 1000)]
    [int]$EmployeeCount = 25,

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 1000)]
    [int]$ProductCount = 10,

    [Parameter(Mandatory = $false)]
    [string]$Locale = 'en_US',

    [Parameter(Mandatory = $false)]
    [int]$Seed,

    [Parameter(Mandatory = $false)]
    [string]$Path
)

$CommonParams = @{ Locale = $Locale }
if ($PSBoundParameters.ContainsKey('Seed')) { $CommonParams.Seed = $Seed }

Write-Verbose "Creating [ $CompanyCount ] companies"
$Companies = @(Get-FakeCompany -Quantity $CompanyCount @CommonParams | ForEach-Object {
    [PSCustomObject]@{
        CompanyId   = $_.id
        Name        = $_.name
        Email       = $_.email
        Phone       = $_.phone
        Country     = $_.country
        Website     = $_.website
    }
})

Write-Verbose "Creating [ $EmployeeCount ] employees"
$EmployeeFields = [ordered]@{
    employeeId  = 'counter'
    firstName   = 'firstName'
    lastName    = 'lastName'
    email       = 'companyEmail'
    phone       = 'phone'
    hired       = 'date'
    userName    = 'userName'
}
$Employees = @(Get-FakeCustomData -Field $EmployeeFields -Quantity $EmployeeCount @CommonParams | ForEach-Object {
    # The company is picked from the employee id so the same seed always creates the same assignments
    $Company = $Companies[($_.employeeId - 1) % $Companies.Count]
    [PSCustomObject]@{
        EmployeeId  = $_.employeeId
        CompanyId   = $Company.CompanyId
        FirstName   = $_.firstName
        LastName    = $_.lastName
        Email       = $_.email
        Phone       = $_.phone
        Hired       = $_.hired
        UserName    = $_.userName
    }
})

Write-Verbose "Creating [ $ProductCount ] products"
$Products = @(Get-FakeProduct -Quantity $ProductCount -CategoriesType 'string' @CommonParams | ForEach-Object {
    [PSCustomObject]@{
        ProductId   = $_.id
        Name        = $_.name
        Ean         = $_.ean
        NetPrice    = $_.net_price
        Taxes       = $_.taxes
        Price       = $_.price
        Categories  = @($_.categories) -join ', '
    }
})

if ($Path) {

    if (-not (Test-Path -Path $Path)) { New-Item -Path $Path -ItemType Directory -Force > $null }

    $Companies  | Export-Csv -Path (Join-Path -Path $Path -ChildPath 'Companies.csv') -NoTypeInformation -Encoding UTF8
    $Employees  | Export-Csv -Path (Join-Path -Path $Path -ChildPath 'Employees.csv') -NoTypeInformation -Encoding UTF8
    $Products   | Export-Csv -Path (Join-Path -Path $Path -ChildPath 'Products.csv') -NoTypeInformation -Encoding UTF8

    Write-Verbose "Saved the sample data to [ $Path ]"

}

[PSCustomObject]@{
    Companies   = $Companies
    Employees   = $Employees
    Products    = $Products
}
