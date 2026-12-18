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
