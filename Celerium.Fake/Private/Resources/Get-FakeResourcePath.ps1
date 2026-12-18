function Get-FakeResourcePath {
<#
    .SYNOPSIS
        Gets the path of the Celerium.Fake Resources folder or of a file in it

    .DESCRIPTION
        The Get-FakeResourcePath cmdlet returns the full path of the Resources folder of the
        Celerium.Fake module, or the full path of a file in the Resources folder

        The path is based on the location the module was imported from, so it works for both the
        source module & the built module without hard coded paths

        This is an internal helper function

    .PARAMETER Name
        The name of a file in the Resources folder

        Only a file name can be used, paths such as ..\file.psd1 are not allowed

    .EXAMPLE
        Get-FakeResourcePath

        Returns the full path of the Resources folder

    .EXAMPLE
        Get-FakeResourcePath -Name 'FakeApiReference.psd1'

        Returns the full path of the FakeApiReference.psd1 file, an error is thrown when the file does not exist

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeResourcePath.html
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [ValidatePattern('^[\w\-. ]+$')]
        [ValidateScript({ $_ -notmatch '^\.+$' })]
        [string]$Name
    )

    begin {}

    process {

        $ModuleBase = $MyInvocation.MyCommand.Module.ModuleBase
        if (-not $ModuleBase) {
            throw "Unable to find the Celerium.Fake module folder, import the module with Import-Module to continue"
        }

        $ResourcePath = Join-Path -Path $ModuleBase -ChildPath 'Resources'
        if ($Name) { $ResourcePath = Join-Path -Path $ResourcePath -ChildPath $Name }

        if (-not (Test-Path -LiteralPath $ResourcePath)) {
            throw "The Celerium.Fake resource [ $ResourcePath ] was not found"
        }

        return $ResourcePath

    }

    end {}

}
