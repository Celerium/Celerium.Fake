# Shared helpers for the Celerium.Fake Pester tests
# This file is dot-sourced by each test file & is not a test file itself

function Get-TestRootPath {
    # The tests folder lives directly under the repository root
    return (Split-Path -Path $PSScriptRoot -Parent)
}

function Get-TestModulePath {
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget
    )

    $RootPath = Get-TestRootPath

    switch ($BuildTarget) {
        'built'     { return Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version }
        'notBuilt'  { return Join-Path -Path $RootPath -ChildPath $ModuleName }
    }
}

function Import-TestModule {
    <#
        Imports the module that is being tested

        The FAKE_BASE_URI environment variable is removed during the import so that
        unit tests always start from a clean state, unless -KeepEnvironment is used (live tests)
    #>
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget,

        [switch]$KeepEnvironment
    )

    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }

    $Saved = @{}
    if (-not $KeepEnvironment) {
        foreach ($Name in @('FAKE_BASE_URI')) {
            $Saved[$Name] = [Environment]::GetEnvironmentVariable($Name)
            [Environment]::SetEnvironmentVariable($Name, $null)
        }
    }

    try     { Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop *> $null }
    finally { foreach ($Name in $Saved.Keys) { [Environment]::SetEnvironmentVariable($Name, $Saved[$Name]) } }
}

function Remove-TestModule {
    param ([string]$ModuleName)

    foreach ($Name in 'FakeModuleBaseURI', 'FakeModuleUserAgent') {
        Remove-Variable -Name $Name -Scope Global -Force -ErrorAction SilentlyContinue
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

function Add-FakeHttpException {
    # Windows PowerShell & PowerShell Core use different exception types, this type works for both
    if (-not ('FakeHttpException' -as [type])) {
        Add-Type -TypeDefinition @'
public class FakeHttpException : System.Exception
{
    public object Response { get; set; }
    public FakeHttpException(string message) : base(message) { }
}
'@
    }
}

function New-FakeWebResponse {
    # Creates an object that looks like the Invoke-WebRequest response of the Faker API
    param (
        [AllowEmptyString()]
        [string]$Content = '{"status":"OK","code":200,"locale":"en_US","seed":null,"total":1,"data":[{"id":1}]}',

        [string]$ContentType = 'application/json'
    )

    [PSCustomObject]@{
        StatusCode          = 200
        Headers             = @{ 'Content-Type' = $ContentType }
        RawContentStream    = [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes($Content))
    }
}

function New-FakeApiContent {
    # Creates the JSON of a successful Faker API response with the defined records
    param (
        [object[]]$Data = @( @{ id = 1 } ),
        [string]$Locale = 'en_US'
    )

    $Body = [ordered]@{
        status  = 'OK'
        code    = 200
        locale  = $Locale
        seed    = $null
        total   = @($Data).Count
        data    = @($Data)
    }

    return (ConvertTo-Json -InputObject $Body -Depth 10 -Compress)
}

function Get-TestEndpointData {
    # Reads the endpoints.csv tracking file used to generate the documentation
    $CsvPath = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'docs') -ChildPath 'endpoints.csv'
    $Rows    = @(Import-Csv -Path $CsvPath)

    # Pester only exposes the keys of hashtables as variables in -ForEach tests
    $Endpoints = @($Rows | Where-Object { $_.Category -ne 'Internal' -and $_.EndpointUri -like '/api/v2/*' } | ForEach-Object {
        @{
            FunctionName    = $_.Function
            EndpointUri     = $_.EndpointUri
            ResourceUri     = $_.EndpointUri -replace '^/api/v2', ''
            HttpMethod      = $_.Method
            Category        = $_.Category
        }
    })

    [PSCustomObject]@{
        Endpoints   = $Endpoints
        Rows        = $Rows
    }
}
