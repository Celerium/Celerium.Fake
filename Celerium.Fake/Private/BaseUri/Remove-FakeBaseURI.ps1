function Remove-FakeBaseURI {
<#
    .SYNOPSIS
        Removes the Faker API base URI global variable

    .DESCRIPTION
        The Remove-FakeBaseURI cmdlet removes the Faker API base URI from
        the global variable

        Run Add-FakeBaseURI to set the base URI again

    .EXAMPLE
        Remove-FakeBaseURI

        Removes the Faker API base URI value from the global variable

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Remove-FakeBaseURI.html
#>

    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'None')]
    param ()

    begin {}

    process {

        switch ([bool]$FakeModuleBaseURI) {

            $true   {
                if ($PSCmdlet.ShouldProcess('FakeModuleBaseURI')) {
                    Remove-Variable -Name 'FakeModuleBaseURI' -Scope Global -Force
                }
            }
            $false  { Write-Warning "The Faker API base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}
