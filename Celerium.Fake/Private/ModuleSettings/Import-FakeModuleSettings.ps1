function Import-FakeModuleSettings {
<#
    .SYNOPSIS
        Imports the Celerium.Fake configuration settings to the current session

    .DESCRIPTION
        The Import-FakeModuleSettings cmdlet imports the Faker API base URI stored in the
        Celerium.Fake configuration file to the users current session & sets the user agent
        that is sent with every request

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Fake

        The FAKE_BASE_URI environment variable is also supported and takes
        precedence over the value stored in the configuration file

        When no base URI is found the default base URI (https://fakerapi.it/api/v2) is used

        This function runs automatically when the module is imported

    .PARAMETER FakeConfigPath
        Define the location of the Celerium.Fake configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Fake

    .PARAMETER FakeConfigFile
        Define the name of the Celerium.Fake configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-FakeModuleSettings

        Validates that the configuration file created with the Export-FakeModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the Celerium.Fake configuration file is:
            $env:USERPROFILE\Celerium.Fake\config.psd1

    .EXAMPLE
        Import-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -FakeConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-FakeModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the Celerium.Fake configuration file in this example is:
            C:\Celerium.Fake\MyConfig.psd1

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Import-FakeModuleSettings.html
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

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $LogSplat       = @{ FunctionName = $FunctionName }

        $FakeConfig     = Join-Path -Path $FakeConfigPath -ChildPath $FakeConfigFile

        $ModuleVersion  = if ($MyInvocation.MyCommand.Module.Version) { $MyInvocation.MyCommand.Module.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.Fake/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.Fake/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.Fake/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "FakeModuleUserAgent" -Value $UserAgent -Scope Global -Force

        if (Test-Path -Path $FakeConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $FakeConfig -ErrorAction Stop

                if ($TempConfig.FakeModuleBaseURI) {
                    Add-FakeBaseURI -BaseURI $TempConfig.FakeModuleBaseURI
                }

                Write-FakeLog @LogSplat -Message "Celerium.Fake module configuration loaded successfully from [ $FakeConfig ]"
            }
            catch {
                Write-Warning "The Celerium.Fake module configuration at [ $FakeConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-FakeLog @LogSplat -Message "No configuration file found at [ $FakeConfig ], the default settings are used"
        }

        # The environment variable takes precedence over the configuration file
        if ($env:FAKE_BASE_URI) {
            try { Add-FakeBaseURI -BaseURI $env:FAKE_BASE_URI }
            catch { Write-Warning "The FAKE_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        # The default base URI is used when no base URI was defined
        if (-not $FakeModuleBaseURI) { Add-FakeBaseURI }

    }

    end {}

}
