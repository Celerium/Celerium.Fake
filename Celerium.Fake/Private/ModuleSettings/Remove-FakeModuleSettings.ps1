function Remove-FakeModuleSettings {
<#
    .SYNOPSIS
        Removes the stored Celerium.Fake configuration folder

    .DESCRIPTION
        The Remove-FakeModuleSettings cmdlet removes the Celerium.Fake configuration folder and its files
        This cmdlet also has the option to remove the Celerium.Fake base URI variable as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.Fake

    .PARAMETER FakeConfigPath
        Define the location of the Celerium.Fake configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.Fake

    .PARAMETER AndVariables
        Define if the Celerium.Fake base URI variable should be removed as well

        By default the variable is not removed

    .EXAMPLE
        Remove-FakeModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the Celerium.Fake configuration folder is:
            $env:USERPROFILE\Celerium.Fake

    .EXAMPLE
        Remove-FakeModuleSettings -FakeConfigPath C:\Celerium.Fake -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If the base URI variable exists then it is removed as well

        The location of the Celerium.Fake configuration folder in this example is:
            C:\Celerium.Fake

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Remove-FakeModuleSettings.html
#>

    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'None')]
    param (
        [Parameter()]
        [Alias('FakeConfPath')]
        [string]$FakeConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Fake"}else{".Celerium.Fake"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if (Test-Path -Path $FakeConfigPath) {

            if ($PSCmdlet.ShouldProcess($FakeConfigPath, 'Remove the Celerium.Fake configuration folder')) {

                try {
                    Remove-Item -Path $FakeConfigPath -Recurse -Force -ErrorAction Stop
                }
                catch {
                    Write-Error "The Celerium.Fake configuration folder could not be removed from [ $FakeConfigPath ]: $($_.Exception.Message)"
                    return
                }

                if ($AndVariables) {
                    Remove-FakeBaseURI
                }

                if (-not (Test-Path -Path $FakeConfigPath)) {
                    Write-Output "The Celerium.Fake configuration folder has been removed successfully from [ $FakeConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.Fake configuration folder could not be removed from [ $FakeConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $FakeConfigPath ]"
        }

    }

    end {}

}
