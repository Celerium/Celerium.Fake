function Get-FakeModuleSettings {
<#
    .SYNOPSIS
        Gets the saved Celerium.Fake configuration settings

    .DESCRIPTION
        The Get-FakeModuleSettings cmdlet gets the saved Celerium.Fake configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Fake

    .PARAMETER FakeConfigPath
        Define the location of the Celerium.Fake configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Fake

    .PARAMETER FakeConfigFile
        Define the name of the Celerium.Fake configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the Celerium.Fake configuration file

    .EXAMPLE
        Get-FakeModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-FakeModuleSettings cmdlet

        The default location of the Celerium.Fake configuration file is:
            $env:USERPROFILE\Celerium.Fake\config.psd1

    .EXAMPLE
        Get-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -FakeConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the Celerium.Fake configuration file in this example is:
            C:\Celerium.Fake\MyConfig.psd1

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeModuleSettings.html
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [Alias('FakeConfPath')]
        [string]$FakeConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Fake"}else{".Celerium.Fake"}) ),

        [Parameter()]
        [Alias('FakeConfFile')]
        [string]$FakeConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $FakeConfig = Join-Path -Path $FakeConfigPath -ChildPath $FakeConfigFile
    }

    process {

        if (Test-Path -Path $FakeConfig) {

            if ($OpenConfigFile) {
                Invoke-Item -Path $FakeConfig
            }
            else {
                Import-PowerShellDataFile -Path $FakeConfig
            }

        }
        else {
            Write-FakeLog -FunctionName $MyInvocation.MyCommand.Name -Message "No configuration file found at [ $FakeConfig ]"
        }

    }

    end {}

}
