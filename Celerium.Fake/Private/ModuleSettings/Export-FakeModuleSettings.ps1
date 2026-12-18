function Export-FakeModuleSettings {
<#
    .SYNOPSIS
        Exports the Faker API base URI to a configuration file

    .DESCRIPTION
        The Export-FakeModuleSettings cmdlet exports the Faker API base URI to a configuration file
        so that it is loaded automatically when the module is imported

        The Faker API does not use authentication, no API key or other secret is stored

    .PARAMETER FakeConfigPath
        Define the location to store the Celerium.Fake configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Fake

    .PARAMETER FakeConfigFile
        Define the name of the Celerium.Fake configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-FakeModuleSettings

        Validates that the base URI is set then exports its value
        to the current user's Celerium.Fake configuration file located at:
            $env:USERPROFILE\Celerium.Fake\config.psd1

    .EXAMPLE
        Export-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -FakeConfigFile MyConfig.psd1

        Validates that the base URI is set then exports its value
        to the current user's Celerium.Fake configuration file located at:
            C:\Celerium.Fake\MyConfig.psd1

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Export-FakeModuleSettings.html
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [Alias('FakeConfPath')]
        [string]$FakeConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Fake"}else{".Celerium.Fake"}) ),

        [Parameter()]
        [Alias('FakeConfFile')]
        [string]$FakeConfigFile = 'config.psd1'
    )

    begin {}

    process {

        $FakeConfig = Join-Path -Path $FakeConfigPath -ChildPath $FakeConfigFile

        if (-not (Get-Variable -Name 'FakeModuleBaseURI' -Scope Global -ErrorAction SilentlyContinue)) {
            throw "Failed to export the Celerium.Fake module settings, the required module variable [ FakeModuleBaseURI ] is not set. Run Add-FakeBaseURI to continue"
        }

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $FakeConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $FakeConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    FakeModuleBaseURI = '$($FakeModuleBaseURI -replace "'","''")'
}
"@ | Out-File -FilePath $FakeConfig -Encoding utf8 -Force

        Write-FakeLog -FunctionName $MyInvocation.MyCommand.Name -Message "Exported the Celerium.Fake module settings to [ $FakeConfig ]"

    }

    end {}

}
