<#
.SYNOPSIS
    Synchronizes the NestedModules, FunctionsToExport, & AliasesToExport of a module manifest

.DESCRIPTION
    The Update-CeleriumModuleManifest script synchronizes the NestedModules, FunctionsToExport,
    & AliasesToExport entries of the source module manifest with the functions in the
    Private & Public folders of the module

        - NestedModules         - Every .ps1 file in the Private & Public folders
        - FunctionsToExport     - Every function defined in those files
        - AliasesToExport       - Every alias defined with the [Alias()] attribute of those functions

    Only those three entries are changed, the rest of the manifest (including comments) is kept as is

    Always run this script with its path (./build/Update-CeleriumModuleManifest.ps1), PowerShellGet
    has a command with a similar name

.PARAMETER ModuleName
    The name of the module to update

    Default value: Celerium.Fake

.EXAMPLE
    ./build/Update-CeleriumModuleManifest.ps1

    Updates the Celerium.Fake\Celerium.Fake.psd1 manifest

.EXAMPLE
    ./build/Update-CeleriumModuleManifest.ps1 -WhatIf -Verbose

    Shows the functions & files that would be written to the manifest without changing it

.INPUTS
    N/A

.OUTPUTS
    N/A

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Update-CeleriumModuleManifest.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@celerium.org
        Updated: 2026-12-18

    TODO:

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.Fake'
    )

#EndRegion  [ Parameters ]

#Region     [ Main Code ]

try {

    $RootPath       = Split-Path -Path $PSScriptRoot -Parent
    $ModulePath     = Join-Path -Path $RootPath -ChildPath $ModuleName
    $ManifestPath   = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    if (-not (Test-Path -Path $ManifestPath -PathType Leaf)) {
        throw "The module manifest [ $ManifestPath ] was not found"
    }

    $SourceFiles = @(
        foreach ($Folder in 'Private', 'Public') {
            $FolderPath = Join-Path -Path $ModulePath -ChildPath $Folder
            if (Test-Path -Path $FolderPath) { Get-ChildItem -Path $FolderPath -Filter '*.ps1' -File -Recurse }
        }
    )

    $NestedModules  = [System.Collections.Generic.List[string]]::new()
    $Functions      = [System.Collections.Generic.List[string]]::new()
    $Aliases        = [System.Collections.Generic.List[string]]::new()

    foreach ($File in $SourceFiles) {

        $RelativePath = $File.FullName.Substring($ModulePath.Length).TrimStart('\', '/') -replace '\\', '/'
        $NestedModules.Add($RelativePath)

        $ParseErrors = $null
        $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$ParseErrors)
        if ($ParseErrors) { throw "The file [ $RelativePath ] has parse errors - $($ParseErrors[0].Message)" }

        foreach ($Function in @($Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] })) {

            $Functions.Add($Function.Name)

            $AliasAttributes = @($Function.Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' })
            foreach ($Attribute in $AliasAttributes) {
                foreach ($Argument in $Attribute.PositionalArguments) { $Aliases.Add($Argument.SafeGetValue()) }
            }

        }

    }

    $NestedModules  = @($NestedModules | Sort-Object { $_ } -CaseSensitive)
    $Functions      = @($Functions | Sort-Object -Unique)
    $Aliases        = @($Aliases | Sort-Object -Unique)

    Write-Verbose "Found [ $($NestedModules.Count) ] files, [ $($Functions.Count) ] functions, & [ $($Aliases.Count) ] aliases"

    function Format-ManifestArray {
        param ([string[]]$Values, [string]$Indent)
        if ($Values.Count -eq 0) { return '@()' }
        return "@(`n" + (($Values | ForEach-Object { "$Indent'$_'" }) -join ",`n") + "`n" + $Indent.Substring(4) + ')'
    }

    $Content = [System.IO.File]::ReadAllText($ManifestPath)
    $Updated = $Content

    $Replacements = [ordered]@{
        NestedModules       = Format-ManifestArray -Values $NestedModules -Indent (' ' * 8)
        FunctionsToExport   = Format-ManifestArray -Values $Functions -Indent (' ' * 8)
        AliasesToExport     = Format-ManifestArray -Values $Aliases -Indent (' ' * 8)
    }

    foreach ($Key in $Replacements.Keys) {

        $Pattern = "(?ms)^(\s*)$Key\s*=\s*@\(.*?\)"
        if ($Updated -notmatch $Pattern) { throw "The manifest entry [ $Key ] was not found in [ $ManifestPath ]" }

        $Value = $Replacements[$Key]
        $Updated = ([regex]$Pattern).Replace($Updated, [System.Text.RegularExpressions.MatchEvaluator]{ param ($Match) "$($Match.Groups[1].Value)$Key = $Value" }, 1)

    }

    $Updated = $Updated -replace "`r`n", "`n"
    if ($Content.Contains("`r`n")) { $Updated = $Updated -replace "`n", "`r`n" }

    if ($Updated -eq $Content) {
        Write-Verbose "The manifest [ $ManifestPath ] is up to date"
    }
    elseif ($PSCmdlet.ShouldProcess($ManifestPath, 'Update NestedModules, FunctionsToExport, & AliasesToExport')) {
        [System.IO.File]::WriteAllText($ManifestPath, $Updated, [System.Text.UTF8Encoding]::new($false))
        Write-Verbose "Updated the manifest [ $ManifestPath ]"
    }

    $null = Test-ModuleManifest -Path $ManifestPath -ErrorAction Stop

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Main Code ]
