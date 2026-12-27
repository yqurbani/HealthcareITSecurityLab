#Requires -Version 5.1
# Run as the standard lab user. Test file handles without changing any data.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Lab.ps1"
$identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
$role = $Roles | Where-Object { $identity.Name -eq "$env:COMPUTERNAME\Lab$_" }
if (-not $role) { throw 'Sign in as one of the four local lab accounts first.' }

function Test-FileHandle {
    param([string]$Path, [System.IO.FileAccess]$Access)
    try {
        $stream = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, $Access, [System.IO.FileShare]::ReadWrite)
        $stream.Dispose()
        return $true
    } catch {
        # Missing files, locks and other errors must never count as a successful denial.
        if ($_.Exception.GetBaseException() -is [System.UnauthorizedAccessException]) { return $false }
        throw
    }
}

foreach ($row in $Policy) {
    $file = Join-Path $LabRoot "$($row.Folder)\sample.txt"
    $read = Test-FileHandle -Path $file -Access Read
    $write = Test-FileHandle -Path $file -Access Write
    $observed = if ($read -and $write) { 'ReadWrite' } elseif ($read) { 'Read' } elseif ($write) { 'WriteOnly' } else { 'None' }
    $result = if ($row.$role -eq $observed) { 'Pass' } else { 'Investigate' }
    [pscustomobject]@{
        Role = $role
        Folder = $row.Folder
        Expected = $row.$role
        Observed = $observed
        Result = $result
    }
}
