#Requires -Version 5.1
[CmdletBinding(DefaultParameterSetName='Demo')]
param(
    [Parameter(ParameterSetName='Demo')][switch]$Demo,
    [Parameter(ParameterSetName='Live', Mandatory=$true)][switch]$Live
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/Lab.ps1"

function Get-RuleLevel {
    param($Rules, $Sid)
    if ($Rules.Count -eq 0) { return 'None' }
    if ($Rules.Count -ne 1) { return "Review ($($Rules.Count) entries)" }
    $entry = $Rules[0]
    foreach ($level in @('Read','ReadWrite','Admin')) {
        $wanted = New-LabRule -Sid $Sid -Level $level
        if ($entry.AccessControlType -eq $wanted.AccessControlType -and
            $entry.FileSystemRights -eq $wanted.FileSystemRights -and
            $entry.InheritanceFlags -eq $wanted.InheritanceFlags -and
            $entry.PropagationFlags -eq $wanted.PropagationFlags -and
            -not $entry.IsInherited) {
            return $level
        }
    }
    return "Review ($($entry.AccessControlType) $($entry.FileSystemRights), scope $($entry.InheritanceFlags), inherited $($entry.IsInherited))"
}

function New-Finding {
    param($Folder, $Role, $Expected, $Observed)
    $status = if ($Observed -ceq $Expected) { 'Match' } else { 'Review' }
    [pscustomobject]@{
        Mode = $mode
        Folder = $Folder
        Role = $Role
        Expected = $Expected
        Observed = $Observed
        Status = $status
    }
}

if ($Live) {
    $mode = 'Live'
    $ids = [ordered]@{}
    foreach ($role in $Roles) {
        $ids[$role] = (Get-LocalGroup -Name "Clinic_$role").SID.Value
    }
    $ids['SYSTEM'] = 'S-1-5-18'
    $ids['Administrators'] = 'S-1-5-32-544'
} else {
    $mode = 'Demo'
    $sample = @(Import-Csv -LiteralPath "$PSScriptRoot/examples/DemoInventory.csv")
    if ($sample.Count -ne 16) { throw 'Demo inventory requires 16 observations.' }
}

$results = foreach ($row in $Policy) {
    $folder = $row.Folder
    if ($Live) {
        $acl = Get-Acl -LiteralPath (Join-Path $LabRoot $folder)
        $entries = @($acl.GetAccessRules($true, $true, [System.Security.Principal.SecurityIdentifier]))
        foreach ($name in $ids.Keys) {
            $sid = $ids[$name]
            $matching = @($entries | Where-Object { $_.IdentityReference.Value -eq $sid })
            $expected = if ($name -in $Roles) { $row.$name } else { 'Admin' }
            $observed = Get-RuleLevel -Rules $matching -Sid $sid
            New-Finding $folder $name $expected $observed
        }
        foreach ($entry in $entries) {
            if ($entry.IdentityReference.Value -notin $ids.Values) {
                New-Finding $folder $entry.IdentityReference.Value 'None' "$($entry.AccessControlType) $($entry.FileSystemRights)"
            }
        }
        if (-not $acl.AreAccessRulesProtected) {
            New-Finding $folder 'Inheritance' 'Blocked' 'Enabled'
        }
    } else {
        foreach ($role in $Roles) {
            $match = @($sample | Where-Object { $_.Folder -eq $folder -and $_.Role -eq $role })
            if ($match.Count -ne 1) { throw "Missing or duplicate demo entry for $folder and $role" }
            New-Finding $folder $role $row.$role $match[0].Observed
        }
    }
}
$reportDir = Join-Path $PSScriptRoot 'reports'
New-Item -Path $reportDir -ItemType Directory -Force | Out-Null
$report = Join-Path $reportDir "$mode-Audit.csv"
$results | Export-Csv -LiteralPath $report -NoTypeInformation -Encoding UTF8
Write-Host "$mode audit | $(@($results | Where-Object Status -eq 'Review').Count) for review | $report"
$results
