#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
foreach ($script in Get-ChildItem -LiteralPath $root -Recurse -Filter '*.ps1') {
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { throw "$($script.Name) $($errors[0].Message)" }
}
$actual = @(& "$root/SecurityAudit.ps1" -Demo)
$expected = @(Import-Csv -LiteralPath "$root/examples/SecurityAudit.csv")
$columns = @('Mode','Folder','Role','Expected','Observed','Status')
if ($actual.Count -ne 16 -or @($actual | Where-Object Status -eq 'Review').Count -ne 2) {
    throw 'Expected 16 demo rows and two findings.'
}
if (Compare-Object $expected $actual -Property $columns -CaseSensitive) { throw 'Unexpected demo output.' }
Write-Host 'All scripts parsed. Demo matches all 16 expected rows.'
