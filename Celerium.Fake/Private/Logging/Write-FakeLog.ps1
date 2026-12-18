function Write-FakeLog {
<#
    .SYNOPSIS
        Writes a Celerium.Fake log message

    .DESCRIPTION
        The Write-FakeLog cmdlet writes a consistently formatted log message to the
        verbose, debug, or warning stream

        Messages are prefixed with the name of the calling function, such as
        [ Get-FakePerson ] - Requesting [ 10 ] records

        The verbose & debug preferences of the calling function are honored, so the
        messages are shown when a public function is called with -Verbose or -Debug

        This is an internal helper function that is used by all public functions

    .PARAMETER Message
        The message to write

    .PARAMETER Level
        The stream the message is written to

        Allowed values:
        'Verbose', 'Debug', 'Warning'

        Default value: Verbose

    .PARAMETER FunctionName
        The name of the calling function that is used as the message prefix

    .PARAMETER Indent
        Indents the message, used for detail messages that belong to a previous message

    .EXAMPLE
        Write-FakeLog -FunctionName 'Get-FakePerson' -Message "Generated [ 10 ] records for [ /persons ]"

        Writes "[ Get-FakePerson ] - Generated [ 10 ] records for [ /persons ]" to the verbose stream

    .EXAMPLE
        $LogSplat = @{ FunctionName = $MyInvocation.MyCommand.Name }
        Write-FakeLog @LogSplat -Message "Query string [ _quantity=5 ]" -Indent

        Writes an indented message to the verbose stream using a splatted function name

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Write-FakeLog.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [AllowEmptyString()]
        [string]$Message,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Verbose', 'Debug', 'Warning')]
        [string]$Level = 'Verbose',

        [Parameter(Mandatory = $false)]
        [string]$FunctionName,

        [Parameter(Mandatory = $false)]
        [switch]$Indent
    )

    begin {}

    process {

        $Prefix = if ($FunctionName) { "[ $FunctionName ] - " } else { '' }
        $Text   = if ($Indent) { "$Prefix    $Message" } else { "$Prefix$Message" }

        switch ($Level) {
            'Debug'     { Write-Debug -Message $Text }
            'Warning'   { Write-Warning -Message $Text }
            default     { Write-Verbose -Message $Text }
        }

    }

    end {}

}
