#Region '.\Private\ApiCalls\ConvertTo-FakeQueryString.ps1' -1

function ConvertTo-FakeQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters into a query string

    .DESCRIPTION
        The ConvertTo-FakeQueryString cmdlet converts & formats a dictionary of
        parameters into a url encoded query string that is later appended to
        the resource uri of a Faker API call

        This is an internal helper function that is used by Invoke-FakeRequest

        Conversion rules:
            - The order of the dictionary is kept, use an ordered dictionary for a predictable order
            - $null values are skipped
            - Names & values are url encoded, the leading underscore of Faker API parameters is kept
            - Dates are formatted as yyyy-MM-dd (the Y-m-d format of the Faker API)
            - Booleans are sent as lowercase true\false
            - Numbers are formatted with the invariant culture, so 10.35 is never sent as 10,35
            - Arrays, hashtables, & objects are not supported & throw an error

    .PARAMETER UriFilter
        Dictionary of query string parameters

    .EXAMPLE
        ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_quantity' = 5; '_locale' = 'fr_FR' })

        Returns '_quantity=5&_locale=fr_FR'

    .EXAMPLE
        ConvertTo-FakeQueryString -UriFilter ([ordered]@{ '_birthday_start' = [datetime]'2000-01-31'; 'full name' = 'name' })

        Returns '_birthday_start=2000-01-31&full%20name=name'

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/ConvertTo-FakeQueryString.html
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [System.Collections.IDictionary]$UriFilter
    )

    begin {}

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) { return '' }

        $Pairs = foreach ($Key in @($UriFilter.Keys)) {

            $Value = $UriFilter[$Key]
            if ($null -eq $Value) { continue }

            if ([string]::IsNullOrWhiteSpace("$Key")) {
                throw "A query string parameter name cannot be empty"
            }

            $Text = if ($Value -is [bool]) { $Value.ToString().ToLowerInvariant() }
                    elseif ($Value -is [System.Management.Automation.SwitchParameter]) { $Value.IsPresent.ToString().ToLowerInvariant() }
                    elseif ($Value -is [datetime]) { $Value.ToString('yyyy-MM-dd', [System.Globalization.CultureInfo]::InvariantCulture) }
                    elseif ($Value -is [string] -or $Value -is [char] -or $Value -is [ValueType]) { [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture) }
                    else { throw "The value of the query string parameter [ $Key ] must be a single value, a [ $($Value.GetType().FullName) ] is not supported" }

            "$([System.Uri]::EscapeDataString("$Key"))=$([System.Uri]::EscapeDataString($Text))"

        }

        return (@($Pairs) -join '&')

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\ConvertTo-FakeQueryString.ps1' 81
#Region '.\Private\ApiCalls\Get-FakeUriParameter.ps1' -1

function Get-FakeUriParameter {
<#
    .SYNOPSIS
        Gets the Faker API query string parameters from a public function

    .DESCRIPTION
        The Get-FakeUriParameter cmdlet filters the bound parameters of a public
        function down to only the ones that are sent as Faker API query string parameters
        & converts their PowerShell names to the Faker API names

        PowerShell common parameters, module parameters (Raw), & any parameter defined with
        -Exclude are removed

        A parameter without a mapping is converted from PascalCase to the underscore prefixed
        snake_case name used by the Faker API, such as Quantity = _quantity & CategoriesType = _categories_type

        The parameters are returned in an ordered dictionary sorted by their Faker API name so that
        the same request always creates the same query string

        This is an internal helper function that is used by all public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters dictionary of the calling function

    .PARAMETER Exclude
        Names of parameters that are not Faker API query string parameters

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to a Faker API parameter name

        Used when the Faker API name is not the snake_case version of the PowerShell name, such as ImageType = _type

    .EXAMPLE
        Get-FakeUriParameter -BoundParameter $PSBoundParameters

        Returns an ordered dictionary such as @{ _locale = 'fr_FR'; _quantity = 5 }

    .EXAMPLE
        Get-FakeUriParameter -BoundParameter $PSBoundParameters -Exclude 'Field' -NameMap @{ ImageType = '_type' }

        Returns the bound parameters except the Field parameter, ImageType is sent as _type

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeUriParameter.html
#>

    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.IDictionary]$BoundParameter,

        [Parameter(Mandatory = $false)]
        [string[]]$Exclude = @(),

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{}
    )

    begin {

        $ExcludedParameters = @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm',
            'Raw'
        ) + $Exclude

    }

    process {

        $Parameters = @{}

        foreach ($Key in @($BoundParameter.Keys)) {

            if ($ExcludedParameters -contains $Key) { continue }

            $ApiName = if ($NameMap.ContainsKey($Key)) { $NameMap[$Key] }
                       else { '_' + ($Key -creplace '(?<=[a-z0-9])([A-Z])', '_$1').ToLowerInvariant() }

            $Parameters[$ApiName] = $BoundParameter[$Key]

        }

        $Names = [string[]]@($Parameters.Keys)
        [System.Array]::Sort($Names, [System.StringComparer]::Ordinal)

        $UriFilter = [ordered]@{}
        foreach ($Name in $Names) { $UriFilter[$Name] = $Parameters[$Name] }

        return $UriFilter

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Get-FakeUriParameter.ps1' 102
#Region '.\Private\ApiCalls\Invoke-FakeRequest.ps1' -1

function Invoke-FakeRequest {
<#
    .SYNOPSIS
        Makes a request to the Faker API

    .DESCRIPTION
        The Invoke-FakeRequest cmdlet sends a GET request to the Faker API & returns
        the generated data

        This is an internal function that is used by all public functions

        The Faker API does not use authentication, every resource is a read-only GET request

        Every Faker API response is wrapped in an object with the status, code, locale, seed,
        total, & data properties. By default only the data property is returned (the generated records),
        use -Raw to return the full response

        Requests that fail because of rate limiting (429) or a temporary server problem (502, 503, 504)
        or a network error are retried up to 3 times. The Faker API allows 60 requests per minute

        An error is thrown when the response is empty, is not valid JSON, does not have an OK status
        & a 200 code, or does not have a data property with an array of records

    .PARAMETER ResourceURI
        Defines the resource uri (url) path of the Faker API resource, such as /persons

        The path is appended to the base URI defined by Add-FakeBaseURI

    .PARAMETER UriFilter
        Dictionary of query string parameters to append to the resource uri, such as
        _quantity, _locale, or the fields of the /custom resource

        Use an ordered dictionary to control the order of the query string parameters

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data) instead of only the data

    .EXAMPLE
        Invoke-FakeRequest -ResourceURI '/persons' -UriFilter ([ordered]@{ _quantity = 5; _locale = 'fr_FR' })

        Returns 5 generated persons that use the fr_FR locale

    .EXAMPLE
        Invoke-FakeRequest -ResourceURI '/places' -Raw

        Returns the full response of the /places resource, including the total & seed properties

    .NOTES
        Endpoint : GET /api/v2/{resource}

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Invoke-FakeRequest.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter(Mandatory = $false)]
        [System.Collections.IDictionary]$UriFilter,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

        $BaseUri = Get-FakeBaseURI -WarningAction SilentlyContinue
        if (-not $BaseUri) {
            throw "No base URI found, please run Add-FakeBaseURI to continue"
        }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

    }

    process {

        $ResourceURI    = '/' + $ResourceURI.TrimStart('/')
        $QueryString    = ConvertTo-FakeQueryString -UriFilter $UriFilter
        $TargetUri      = $BaseUri + $ResourceURI
        if ($QueryString) { $TargetUri = $TargetUri + '?' + $QueryString }

        $InvokeParams = @{
            Method          = 'GET'
            Uri             = $TargetUri
            Headers         = @{ Accept = 'application/json' }
            UseBasicParsing = $true
            ErrorAction     = 'Stop'
        }
        if ($FakeModuleUserAgent) { $InvokeParams.UserAgent = $FakeModuleUserAgent }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Requesting [ GET $TargetUri ]"

        $RetryCount = 0
        $RetryMax   = 3
        $Content    = $null

        while ($null -eq $Content) {

            try {
                $WebResponse    = Invoke-WebRequest @InvokeParams

                # Windows PowerShell decodes responses without a charset as ISO-8859-1, the Faker API returns UTF-8
                $Bytes          = $WebResponse.RawContentStream.ToArray()
                $Content        = [System.Text.Encoding]::UTF8.GetString($Bytes)
            }
            catch {

                $ErrorRecord    = $_
                $StatusCode     = $null
                $RetryAfter     = $null

                if ($ErrorRecord.Exception.Response) {
                    $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                    try {
                        # Retry-After is either a number of seconds or an HTTP date
                        $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                        if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                            if ($ResponseHeaders.RetryAfter.Delta)      { $RetryAfter = [int][Math]::Ceiling($ResponseHeaders.RetryAfter.Delta.TotalSeconds) }
                            elseif ($ResponseHeaders.RetryAfter.Date)   { $RetryAfter = [int][Math]::Ceiling(($ResponseHeaders.RetryAfter.Date - [DateTimeOffset]::UtcNow).TotalSeconds) }
                        }
                        elseif ($ResponseHeaders['Retry-After']) {
                            $HeaderValue    = "$($ResponseHeaders['Retry-After'])".Trim()
                            $Seconds        = 0
                            $RetryDate      = [DateTimeOffset]::MinValue
                            if ([int]::TryParse($HeaderValue, [ref]$Seconds)) { $RetryAfter = $Seconds }
                            elseif ([DateTimeOffset]::TryParse($HeaderValue, [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AssumeUniversal, [ref]$RetryDate)) {
                                $RetryAfter = [int][Math]::Ceiling(($RetryDate - [DateTimeOffset]::UtcNow).TotalSeconds)
                            }
                        }
                        if ($null -ne $RetryAfter -and $RetryAfter -lt 1) { $RetryAfter = 1 }
                    }
                    catch { Write-FakeLog @LogSplat -Message "Unable to read the Retry-After header" -Indent }
                }

                # Windows PowerShell does not always fill ErrorDetails, the body is then read from the response stream
                $ErrorBody = $ErrorRecord.ErrorDetails.Message
                if (-not $ErrorBody -and $ErrorRecord.Exception.Response -and $ErrorRecord.Exception.Response.PSObject.Methods['GetResponseStream']) {
                    try {
                        $Reader     = [System.IO.StreamReader]::new($ErrorRecord.Exception.Response.GetResponseStream())
                        $ErrorBody  = $Reader.ReadToEnd()
                        $Reader.Dispose()
                    }
                    catch { Write-FakeLog @LogSplat -Message "Unable to read the error response body" -Indent }
                }

                # The Faker API returns errors as { "message": "..." }
                $Detail = $ErrorRecord.Exception.Message
                if ($ErrorBody -and $ErrorBody.Trim()) {
                    try {
                        $ApiError = $ErrorBody | ConvertFrom-Json -ErrorAction Stop
                        $Detail = if ($ApiError.message) { "$($ApiError.message)" } else { $ErrorBody.Trim() }
                    }
                    catch { $Detail = $ErrorBody.Trim() }
                }

                $Retryable = ( $null -eq $StatusCode ) -or ( $StatusCode -in 429, 502, 503, 504 )

                if (-not $Retryable) {
                    Write-FakeLog @LogSplat -Level Warning -Message "The [ Invoke_FakeRequest_Parameters & CmdletName_Parameters ] variables can provide extra details"
                    switch ($StatusCode) {
                        404     { throw "Invoke-FakeRequest : [ 404 ] Resource not found, verify the base URI [ $BaseUri ] & the resource - [ $ResourceURI ]" }
                        500     { throw "Invoke-FakeRequest : [ 500 ] $Detail, the Faker API could not generate the data, verify the parameter values - [ $ResourceURI ]" }
                        default { throw "Invoke-FakeRequest : [ $StatusCode ] $Detail - [ $ResourceURI ]" }
                    }
                }

                $RetryCount++
                if ($RetryCount -ge $RetryMax) {
                    throw "Invoke-FakeRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - [ $StatusCode ] $Detail - [ $ResourceURI ]"
                }

                $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                if ($RetryAfter) {
                    # The wait is capped so that a script never hangs, the Faker API rate limit window is 60 seconds
                    $WaitTime = [Math]::Min($RetryAfter, 120)
                    if ($RetryAfter -gt 120) { Write-FakeLog @LogSplat -Level Warning -Message "The Faker API asked to wait [ $RetryAfter ] seconds, waiting [ $WaitTime ] seconds instead" }
                }

                Write-FakeLog @LogSplat -Level Warning -Message "[ $StatusCode ] Retrying request [ $ResourceURI ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                Start-Sleep -Seconds $WaitTime

            }

        }

        if ([string]::IsNullOrWhiteSpace($Content)) {
            throw "Invoke-FakeRequest : The Faker API returned an empty response - [ $ResourceURI ]"
        }

        try {
            $Response = ConvertFrom-Json -InputObject $Content -ErrorAction Stop
        }
        catch {
            throw "Invoke-FakeRequest : The Faker API returned a response that is not valid JSON - [ $ResourceURI ]"
        }

        if ($Response -isnot [System.Management.Automation.PSCustomObject] -or -not $Response.PSObject.Properties['data']) {
            throw "Invoke-FakeRequest : The Faker API returned an unexpected response without a data property - [ $ResourceURI ]"
        }

        # Every Faker API response has an OK status, a 200 code, & an array of records
        if ("$($Response.status)" -ne 'OK' -or ($Response.PSObject.Properties['code'] -and "$($Response.code)" -ne '200')) {
            throw "Invoke-FakeRequest : The Faker API returned the status [ $($Response.status) ] with the code [ $($Response.code) ] - [ $ResourceURI ]"
        }

        if ($Response.data -isnot [array]) {
            throw "Invoke-FakeRequest : The Faker API returned an unexpected response, the data property is not an array of records - [ $ResourceURI ]"
        }

        Write-FakeLog @LogSplat -Message "Received [ $($Response.total) ] records for [ $ResourceURI ] using the locale [ $($Response.locale) ]" -Indent

        if ($Raw) { return $Response }

        foreach ($Item in @($Response.data)) {
            if ($null -ne $Item) { $Item }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Invoke-FakeRequest.ps1' 239
#Region '.\Private\BaseUri\Add-FakeBaseURI.ps1' -1

function Add-FakeBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Faker API connection

    .DESCRIPTION
        The Add-FakeBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all Faker API calls

        The base URI includes the version of the Faker API, by default https://fakerapi.it/api/v2 is used

        Only the scheme, host, & path of the URL are kept, a trailing slash is removed

    .PARAMETER BaseURI
        Sets the base URI for the Faker API connection

        The URL must use https, a self hosted Faker API instance can be used

        Default value: https://fakerapi.it/api/v2

    .EXAMPLE
        Add-FakeBaseURI

        The base URI will use https://fakerapi.it/api/v2

    .EXAMPLE
        'https://faker.example.org/api/v2' | Add-FakeBaseURI

        The base URI is passed in from the pipeline and will use https://faker.example.org/api/v2

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Add-FakeBaseURI.html

    .LINK
        https://fakerapi.it/#base-url
#>

    [CmdletBinding()]
    [Alias('Set-FakeBaseURI')]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://fakerapi.it/api/v2'
    )

    begin {}

    process {

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://fakerapi.it/api/v2"
        }

        # The query string & a trailing slash are removed
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        Write-FakeLog -FunctionName $MyInvocation.MyCommand.Name -Message "Using URI [ $NormalizedUri ]"
        Set-Variable -Name 'FakeModuleBaseURI' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Add-FakeBaseURI.ps1' 69
#Region '.\Private\BaseUri\Get-FakeBaseURI.ps1' -1

function Get-FakeBaseURI {
<#
    .SYNOPSIS
        Shows the Faker API base URI

    .DESCRIPTION
        The Get-FakeBaseURI cmdlet shows the Faker API base URI from
        the global variable

    .EXAMPLE
        Get-FakeBaseURI

        Shows the Faker API base URI value defined in the global variable, such as https://fakerapi.it/api/v2

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Internal/Get-FakeBaseURI.html
#>

    [CmdletBinding()]
    [OutputType([string])]
    param ()

    begin {}

    process {

        if ([bool]$FakeModuleBaseURI) { $FakeModuleBaseURI }
        else { Write-Warning "The Faker API base URI is not set. Run Add-FakeBaseURI to set the base URI." }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Get-FakeBaseURI.ps1' 38
#Region '.\Private\BaseUri\Remove-FakeBaseURI.ps1' -1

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
#EndRegion '.\Private\BaseUri\Remove-FakeBaseURI.ps1' 47
#Region '.\Private\Logging\Write-FakeLog.ps1' -1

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
#EndRegion '.\Private\Logging\Write-FakeLog.ps1' 88
#Region '.\Private\ModuleSettings\Export-FakeModuleSettings.ps1' -1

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
#EndRegion '.\Private\ModuleSettings\Export-FakeModuleSettings.ps1' 86
#Region '.\Private\ModuleSettings\Get-FakeModuleSettings.ps1' -1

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
#EndRegion '.\Private\ModuleSettings\Get-FakeModuleSettings.ps1' 92
#Region '.\Private\ModuleSettings\Import-FakeModuleSettings.ps1' -1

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
#EndRegion '.\Private\ModuleSettings\Import-FakeModuleSettings.ps1' 127
#Region '.\Private\ModuleSettings\Initialize-FakeModuleSettings.ps1' -1

#Used to auto load either baseline settings or saved configurations when the module is imported
Import-FakeModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-FakeModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-FakeModuleSettings.ps1' -1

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

            Remove-Item -Path $FakeConfigPath -Recurse -Force -WhatIf:$WhatIfPreference

            if ($AndVariables) {
                Remove-FakeBaseURI -WhatIf:$WhatIfPreference
            }

            if (-not $WhatIfPreference) {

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
#EndRegion '.\Private\ModuleSettings\Remove-FakeModuleSettings.ps1' 91
#Region '.\Private\Resources\Get-FakeResourcePath.ps1' -1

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
#EndRegion '.\Private\Resources\Get-FakeResourcePath.ps1' 70
#Region '.\Public\Addresses\Get-FakeAddress.ps1' -1

function Get-FakeAddress {
<#
    .SYNOPSIS
        Generates randomized address records using the Faker API

    .DESCRIPTION
        The Get-FakeAddress cmdlet invokes the GET method of the Faker API /addresses resource
        & returns randomly generated addresses

        Each address has the id, street, streetName, buildingNumber, city, zipcode, country,
        country_code, latitude, & longitude properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of address records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the address records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER CountryCode
        Forces the country of the generated addresses

        Use an ISO 3166-1 two letter country code such as FR or a locale such as en_US

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeAddress

        Returns 10 addresses that use the en_US locale

    .EXAMPLE
        Get-FakeAddress -Quantity 5 -Locale 'fr_FR' -CountryCode 'FR'

        Returns 5 French addresses located in France

    .EXAMPLE
        Get-FakeAddress -Quantity 1 -Seed 12345 -Raw

        Returns the full response, the same address is returned every time the seed 12345 is used

    .NOTES
        Endpoint : GET /api/v2/addresses

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Addresses/Get-FakeAddress.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^([A-Za-z]{2}|[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2})$', Options = 'None')]
        [string]$CountryCode,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/addresses'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Addresses\Get-FakeAddress.ps1' 115
#Region '.\Public\Books\Get-FakeBook.ps1' -1

function Get-FakeBook {
<#
    .SYNOPSIS
        Generates randomized book records using the Faker API

    .DESCRIPTION
        The Get-FakeBook cmdlet invokes the GET method of the Faker API /books resource
        & returns randomly generated books

        Each book has the id, title, author, genre, description, isbn, image, published, & publisher properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of book records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the book records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeBook

        Returns 10 books that use the en_US locale

    .EXAMPLE
        Get-FakeBook -Quantity 25 -Locale 'it_IT'

        Returns 25 books that use the it_IT locale

    .NOTES
        Endpoint : GET /api/v2/books

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Books/Get-FakeBook.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/books'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Books\Get-FakeBook.ps1' 100
#Region '.\Public\Companies\Get-FakeCompany.ps1' -1

function Get-FakeCompany {
<#
    .SYNOPSIS
        Generates randomized company records using the Faker API

    .DESCRIPTION
        The Get-FakeCompany cmdlet invokes the GET method of the Faker API /companies resource
        & returns randomly generated companies

        Each company has the id, name, email, vat, phone, country, addresses, website, image, & contact properties
        The addresses property is an array of addresses & the contact property is a person

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of company records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the company records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeCompany

        Returns 10 companies that use the en_US locale

    .EXAMPLE
        Get-FakeCompany -Quantity 3 -Locale 'de_DE' | Select-Object -Property name, email, phone

        Returns the name, email, & phone of 3 companies that use the de_DE locale

    .NOTES
        Endpoint : GET /api/v2/companies

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Companies/Get-FakeCompany.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/companies'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Companies\Get-FakeCompany.ps1' 101
#Region '.\Public\CreditCards\Get-FakeCreditCard.ps1' -1

function Get-FakeCreditCard {
<#
    .SYNOPSIS
        Generates randomized credit card records using the Faker API

    .DESCRIPTION
        The Get-FakeCreditCard cmdlet invokes the GET method of the Faker API /creditCards resource
        & returns randomly generated credit cards

        Each credit card has the type, number, expiration, & owner properties

        The generated data is fake & is only meant for testing, it cannot be used for payments

        Version 2 of the Faker API uses the /creditCards path, the /credit_cards path of version 1 returns a 404 error

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of credit card records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the credit card records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeCreditCard

        Returns 10 credit cards that use the en_US locale

    .EXAMPLE
        Get-FakeCreditCard -Quantity 100 -Locale 'en_GB'

        Returns 100 credit cards that use the en_GB locale

    .NOTES
        Endpoint : GET /api/v2/creditCards

    .LINK
        https://celerium.github.io/Celerium.Fake/site/CreditCards/Get-FakeCreditCard.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/creditCards'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\CreditCards\Get-FakeCreditCard.ps1' 104
#Region '.\Public\Custom\Get-FakeCustomData.ps1' -1

function Get-FakeCustomData {
<#
    .SYNOPSIS
        Generates randomized records with custom fields using the Faker API

    .DESCRIPTION
        The Get-FakeCustomData cmdlet invokes the GET method of the Faker API /custom resource
        & returns randomly generated records that only have the requested fields

        Each field is a name & a Faker API field type (provider), such as
        @{ name = 'firstName'; birthday = 'date' }. Every field name is sent as a query string
        parameter with its field type as the value & every generated record has a property for each field

        Run Get-FakeCustomFieldType to list the documented field types, other field types supported
        by the Faker API can also be used. The Faker API returns null for an unknown field type &
        can return a 500 error for some unknown field types

        Field names are validated before the request is sent:
            - A field name cannot start with an underscore, those names are reserved for Faker API parameters
            - A field name cannot contain whitespace, a period, or square brackets, the Faker API changes or rejects them

        Field types are validated before the request is sent:
            - A field type must start with a letter & can only contain letters, numbers, & underscores

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Field
        A dictionary of field names & Faker API field types

        Use an ordered dictionary, such as [ordered]@{ name = 'firstName'; surname = 'lastName' },
        to keep the order of the fields in the generated records

    .PARAMETER Quantity
        The number of records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeCustomData -Field ([ordered]@{ name = 'firstName'; surname = 'lastName'; from = 'country'; birthday = 'date'; vatId = 'vat' })

        Returns 10 records with the name, surname, from, birthday, & vatId properties in that order

    .EXAMPLE
        Get-FakeCustomData -Field @{ login = 'userName'; mail = 'freeEmail'; ip = 'ip' } -Quantity 100 -Locale 'de_DE'

        Returns 100 records with a user name, a free email address, & an IP address that use the de_DE locale

    .EXAMPLE
        Get-FakeCustomData -Field ([ordered]@{ row = 'counter'; pokemon = 'pokemon' }) -Quantity 5 -Seed 1

        Returns 5 numbered records with a Pokemon name, the same records are returned every time the seed 1 is used

    .NOTES
        Endpoint : GET /api/v2/custom

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Custom/Get-FakeCustomData.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [System.Collections.IDictionary]$Field,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

        $KnownTypes     = @(Get-FakeCustomFieldType | ForEach-Object { $_.Name; $_.Alias } | Where-Object { $_ })

    }

    process {

        if ($Field.Count -eq 0) {
            throw "At least one field is required, such as -Field @{ name = 'firstName' }"
        }

        $UriFilter = Get-FakeUriParameter -BoundParameter $PSBoundParameters -Exclude 'Field'

        foreach ($Name in @($Field.Keys)) {

            $FieldName = "$Name"
            $FieldType = "$($Field[$Name])"

            if ([string]::IsNullOrWhiteSpace($FieldName)) {
                throw "A field name cannot be empty"
            }
            if ($FieldName.StartsWith('_')) {
                throw "The field name [ $FieldName ] is not valid, a field name cannot start with an underscore because those names are reserved for Faker API parameters"
            }
            if ($FieldName -match '[\s\.\[\]]') {
                throw "The field name [ $FieldName ] is not valid, a field name cannot contain whitespace, a period, or square brackets"
            }
            if ($FieldType -notmatch '^[A-Za-z][A-Za-z0-9_]*$') {
                throw "The field type [ $FieldType ] of the field [ $FieldName ] is not valid, a field type must start with a letter & can only contain letters, numbers, & underscores"
            }

            if ($KnownTypes -notcontains $FieldType) {
                Write-FakeLog @LogSplat -Message "The field type [ $FieldType ] of the field [ $FieldName ] is not a documented field type, the Faker API returns null for an unsupported field type" -Indent
            }

            $UriFilter[$FieldName] = $FieldType

        }

        $InvokeParams = @{
            ResourceURI = '/custom'
            UriFilter   = $UriFilter
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with [ $($Field.Count) ] custom fields with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Custom\Get-FakeCustomData.ps1' 162
#Region '.\Public\Images\Get-FakeImage.ps1' -1

function Get-FakeImage {
<#
    .SYNOPSIS
        Generates randomized image records using the Faker API

    .DESCRIPTION
        The Get-FakeImage cmdlet invokes the GET method of the Faker API /images resource
        & returns randomly generated image information

        Each image has the title, description, & url properties. The url points to an
        image of the requested size, the image itself is not downloaded

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of image records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the image records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER ImageType
        The type of image, sent as the _type parameter

        Allowed values:
        'any', 'pokemon'

    .PARAMETER Width
        The width of the image in pixels

        The Faker API default is 640

    .PARAMETER Height
        The height of the image in pixels

        The Faker API default is 480

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeImage

        Returns 10 images that are 640 x 480 pixels

    .EXAMPLE
        Get-FakeImage -Quantity 5 -ImageType 'any' -Width 300 -Height 300

        Returns 5 images that are 300 x 300 pixels

    .EXAMPLE
        Get-FakeImage -Quantity 3 -ImageType 'pokemon'

        Returns 3 Pokemon images

    .NOTES
        Endpoint : GET /api/v2/images

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Images/Get-FakeImage.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [ValidateSet('any', 'pokemon')]
        [string]$ImageType,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Width,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Height,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        # ValidateSet is not case sensitive & the Faker API ignores values that are not lowercase
        if ($PSBoundParameters.ContainsKey('ImageType')) { $PSBoundParameters['ImageType'] = $ImageType.ToLowerInvariant() }

        $InvokeParams = @{
            ResourceURI = '/images'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters -NameMap @{ ImageType = '_type' }
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Images\Get-FakeImage.ps1' 137
#Region '.\Public\Persons\Get-FakePerson.ps1' -1

function Get-FakePerson {
<#
    .SYNOPSIS
        Generates randomized person records using the Faker API

    .DESCRIPTION
        The Get-FakePerson cmdlet invokes the GET method of the Faker API /persons resource
        & returns randomly generated personal information

        Each person has the id, firstname, lastname, email, phone, birthday, gender, address,
        website, & image properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of person records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the person records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Gender
        The gender of the generated persons

        Allowed values:
        'male', 'female', 'other'

    .PARAMETER BirthdayStart
        The earliest birthday of the generated persons, only the date is sent (yyyy-MM-dd)

        The Faker API default is 90 years ago

    .PARAMETER BirthdayEnd
        The latest birthday of the generated persons, only the date is sent (yyyy-MM-dd)

        The Faker API default is today
        BirthdayEnd cannot be earlier than BirthdayStart

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakePerson

        Returns 10 persons that use the en_US locale

    .EXAMPLE
        Get-FakePerson -Quantity 10 -Locale 'en_US' -Gender 'female'

        Returns 10 female persons that use the en_US locale

    .EXAMPLE
        Get-FakePerson -Quantity 5 -BirthdayStart '1990-01-01' -BirthdayEnd '1999-12-31'

        Returns 5 persons that were born in the 1990s

    .NOTES
        Endpoint : GET /api/v2/persons

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Persons/Get-FakePerson.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [ValidateSet('male', 'female', 'other')]
        [string]$Gender,

        [Parameter(Mandatory = $false)]
        [datetime]$BirthdayStart,

        [Parameter(Mandatory = $false)]
        [datetime]$BirthdayEnd,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        # The Faker API returns a 500 error when the range is reversed
        if ($PSBoundParameters.ContainsKey('BirthdayStart') -and $PSBoundParameters.ContainsKey('BirthdayEnd') -and $BirthdayStart.Date -gt $BirthdayEnd.Date) {
            throw "BirthdayStart [ $($BirthdayStart.ToString('yyyy-MM-dd')) ] cannot be later than BirthdayEnd [ $($BirthdayEnd.ToString('yyyy-MM-dd')) ]"
        }

        # ValidateSet is not case sensitive & the Faker API ignores values that are not lowercase
        if ($PSBoundParameters.ContainsKey('Gender')) { $PSBoundParameters['Gender'] = $Gender.ToLowerInvariant() }

        $InvokeParams = @{
            ResourceURI = '/persons'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Persons\Get-FakePerson.ps1' 141
#Region '.\Public\Places\Get-FakePlace.ps1' -1

function Get-FakePlace {
<#
    .SYNOPSIS
        Generates randomized geographical place records using the Faker API

    .DESCRIPTION
        The Get-FakePlace cmdlet invokes the GET method of the Faker API /places resource
        & returns randomly generated geographical places

        Each place has the latitude & longitude properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of place records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the place records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakePlace

        Returns 10 places

    .EXAMPLE
        Get-FakePlace -Quantity 100 -Seed 42

        Returns 100 places, the same places are returned every time the seed 42 is used

    .NOTES
        Endpoint : GET /api/v2/places

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Places/Get-FakePlace.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/places'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Places\Get-FakePlace.ps1' 100
#Region '.\Public\Products\Get-FakeProduct.ps1' -1

function Get-FakeProduct {
<#
    .SYNOPSIS
        Generates randomized product records using the Faker API

    .DESCRIPTION
        The Get-FakeProduct cmdlet invokes the GET method of the Faker API /products resource
        & returns randomly generated products

        Each product has the id, name, description, ean, upc, image, images, net_price, taxes,
        price, categories, & tags properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of product records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the product records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER PriceMin
        The minimum net price of the generated products, such as 10.35

        The Faker API default is 0.01

    .PARAMETER PriceMax
        The maximum net price of the generated products, such as 10320.99

        The Faker API does not use a maximum by default
        PriceMax cannot be lower than PriceMin

    .PARAMETER Taxes
        The tax percentage used to calculate the price of the generated products, such as 10 or 10.5

        The Faker API default is 22. The Faker API does not limit the value, decimals,
        negative values, & values above 100 are accepted

        The Faker API ignores a value of 0 & uses the default, so 0 is sent as 0.0

    .PARAMETER CategoriesType
        The format of the categories of the generated products

        The Faker API default is integer

        Allowed values:
        'integer', 'string', 'uuid'

    .PARAMETER CategoriesNumber
        The number of categories of each generated product

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeProduct

        Returns 10 products that use the en_US locale

    .EXAMPLE
        Get-FakeProduct -Quantity 10 -Taxes 10 -CategoriesType 'string'

        Returns 10 products with a 10 percent tax & categories that are strings

    .EXAMPLE
        Get-FakeProduct -Quantity 5 -PriceMin 20.50 -PriceMax 99.99 -CategoriesNumber 2

        Returns 5 products with a net price between 20.50 & 99.99 that each have 2 categories

    .NOTES
        Endpoint : GET /api/v2/products

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Products/Get-FakeProduct.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [double]::MaxValue)]
        [double]$PriceMin,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [double]::MaxValue)]
        [double]$PriceMax,

        [Parameter(Mandatory = $false)]
        [ValidateScript({ -not [double]::IsNaN($_) -and -not [double]::IsInfinity($_) })]
        [double]$Taxes,

        [Parameter(Mandatory = $false)]
        [ValidateSet('integer', 'string', 'uuid')]
        [string]$CategoriesType,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$CategoriesNumber,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        if ($PSBoundParameters.ContainsKey('PriceMin') -and $PSBoundParameters.ContainsKey('PriceMax') -and $PriceMin -gt $PriceMax) {
            throw "PriceMin [ $PriceMin ] cannot be greater than PriceMax [ $PriceMax ]"
        }

        # ValidateSet is not case sensitive & the Faker API ignores values that are not lowercase
        if ($PSBoundParameters.ContainsKey('CategoriesType')) { $PSBoundParameters['CategoriesType'] = $CategoriesType.ToLowerInvariant() }

        # The Faker API treats _taxes=0 as not set & uses its default of 22, 0.0 is honored
        if ($PSBoundParameters.ContainsKey('Taxes') -and $Taxes -eq 0) { $PSBoundParameters['Taxes'] = '0.0' }

        $InvokeParams = @{
            ResourceURI = '/products'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Products\Get-FakeProduct.ps1' 166
#Region '.\Public\Reference\Get-FakeCustomFieldType.ps1' -1

function Get-FakeCustomFieldType {
<#
    .SYNOPSIS
        Lists the documented Faker API custom field types

    .DESCRIPTION
        The Get-FakeCustomFieldType cmdlet lists the field types (providers) that are documented
        for the Faker API /custom resource, such as firstName, date, or country

        Each field type has the Name, Alias, & Example properties. The alias is the documented
        snake_case name of a field type, such as first_name for firstName

        The list is stored in the Resources folder of the module, no request is sent to the Faker API

        A field type is used as a value of the -Field parameter of Get-FakeCustomData
        The Faker API can support field types that are not listed

    .PARAMETER Name
        Filters the field types by name or alias, wildcards are supported

    .EXAMPLE
        Get-FakeCustomFieldType

        Lists every documented custom field type

    .EXAMPLE
        Get-FakeCustomFieldType -Name '*email*'

        Lists the email field types, such as email, freeEmail, & companyEmail

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeCustomFieldType.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name = '*'
    )

    begin {}

    process {

        $Reference = Import-PowerShellDataFile -Path (Get-FakeResourcePath -Name 'FakeApiReference.psd1')

        foreach ($FieldType in $Reference.CustomFieldTypes) {

            if ($FieldType.Name -like $Name -or ($FieldType.Alias -and $FieldType.Alias -like $Name)) {
                [PSCustomObject]@{
                    Name    = $FieldType.Name
                    Alias   = $FieldType.Alias
                    Example = $FieldType.Example
                }
            }

        }

    }

    end {}

}
#EndRegion '.\Public\Reference\Get-FakeCustomFieldType.ps1' 72
#Region '.\Public\Reference\Get-FakeLocale.ps1' -1

function Get-FakeLocale {
<#
    .SYNOPSIS
        Lists the documented Faker API locales

    .DESCRIPTION
        The Get-FakeLocale cmdlet lists the locales that are documented by the Faker API,
        such as en_US, fr_FR, or it_IT

        The list is stored in the Resources folder of the module, no request is sent to the Faker API

        A locale is used with the -Locale parameter of every Get-Fake* function that generates data
        The Faker API can support locales that are not listed & ignores an unknown locale (en_US is used)

    .PARAMETER Name
        Filters the locales by name, wildcards are supported

    .EXAMPLE
        Get-FakeLocale

        Lists every documented locale

    .EXAMPLE
        Get-FakeLocale -Name 'fr_*'

        Lists the French locales, such as fr_BE, fr_CA, fr_CH, & fr_FR

    .NOTES
        N/A - This function does not use a Faker API endpoint

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Reference/Get-FakeLocale.html

    .LINK
        https://fakerapi.it/#params_locale
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name = '*'
    )

    begin {}

    process {

        $Reference = Import-PowerShellDataFile -Path (Get-FakeResourcePath -Name 'FakeApiReference.psd1')

        $Reference.Locales | Where-Object { $_ -like $Name }

    }

    end {}

}
#EndRegion '.\Public\Reference\Get-FakeLocale.ps1' 59
#Region '.\Public\Texts\Get-FakeText.ps1' -1

function Get-FakeText {
<#
    .SYNOPSIS
        Generates randomized text records using the Faker API

    .DESCRIPTION
        The Get-FakeText cmdlet invokes the GET method of the Faker API /texts resource
        & returns randomly generated text content

        Each text has the title, author, genre, & content properties

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of text records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the text records, such as en_US or it_IT

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Characters
        The maximum number of characters of the content of each text

        The Faker API default is 200

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeText

        Returns 10 texts with up to 200 characters of content

    .EXAMPLE
        Get-FakeText -Quantity 3 -Locale 'it_IT' -Characters 250

        Returns 3 texts that use the it_IT locale with up to 250 characters of content

    .NOTES
        Endpoint : GET /api/v2/texts

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Texts/Get-FakeText.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Characters,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        $InvokeParams = @{
            ResourceURI = '/texts'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Texts\Get-FakeText.ps1' 109
#Region '.\Public\Users\Get-FakeUser.ps1' -1

function Get-FakeUser {
<#
    .SYNOPSIS
        Generates randomized user records using the Faker API

    .DESCRIPTION
        The Get-FakeUser cmdlet invokes the GET method of the Faker API /users resource
        & returns randomly generated user account information

        Each user has the id, uuid, firstname, lastname, username, password, email, ip,
        macAddress, website, & image properties

        The generated passwords are random test data & are not secrets

        Only the parameters that are used are sent, the Faker API defaults are used for every other parameter

    .PARAMETER Quantity
        The number of user records to generate

        The Faker API default is 10, the minimum is 1 & the maximum is 1000

    .PARAMETER Locale
        The locale used to generate the user records, such as en_US or fr_FR

        The Faker API default is en_US & an unknown locale is ignored by the Faker API (en_US is used)
        The locale is case sensitive, run Get-FakeLocale to list the documented locales

    .PARAMETER Seed
        A seed for the random generator

        The same request with the same seed always returns the same records

    .PARAMETER Gender
        The gender of the generated users

        Allowed values:
        'male', 'female'

    .PARAMETER Raw
        Returns the full Faker API response (status, code, locale, seed, total, & data)
        instead of only the generated records

    .EXAMPLE
        Get-FakeUser

        Returns 10 users that use the en_US locale

    .EXAMPLE
        Get-FakeUser -Quantity 100 -Gender 'male'

        Returns 100 male users

    .NOTES
        Endpoint : GET /api/v2/users

    .LINK
        https://celerium.github.io/Celerium.Fake/site/Users/Get-FakeUser.html

    .LINK
        https://fakerapi.it/#docs
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$Quantity,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[a-z]{2,3}(_[A-Z][a-z]{3})?_[A-Z]{2}$', Options = 'None')]
        [ArgumentCompleter({ Get-FakeLocale -Name "$($args[2])*" })]
        [string]$Locale,

        [Parameter(Mandatory = $false)]
        [int]$Seed,

        [Parameter(Mandatory = $false)]
        [ValidateSet('male', 'female')]
        [string]$Gender,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $LogSplat       = @{ FunctionName = $FunctionName }

    }

    process {

        # ValidateSet is not case sensitive & the Faker API ignores values that are not lowercase
        if ($PSBoundParameters.ContainsKey('Gender')) { $PSBoundParameters['Gender'] = $Gender.ToLowerInvariant() }

        $InvokeParams = @{
            ResourceURI = '/users'
            UriFilter   = Get-FakeUriParameter -BoundParameter $PSBoundParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-FakeLog @LogSplat -Message "Generating records with the [ $($InvokeParams.ResourceURI) ] resource"

        Invoke-FakeRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Users\Get-FakeUser.ps1' 116

