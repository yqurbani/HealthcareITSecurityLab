#Requires -Version 5.1
#Requires -RunAsAdministrator
#Requires -Modules Microsoft.PowerShell.LocalAccounts
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Lab.ps1"

if (-not [Environment]::Is64BitProcess -or (Get-Volume -DriveLetter C).FileSystem -ne 'NTFS') {
    throw 'Use 64-bit Windows PowerShell with an NTFS C drive.'
}
if (Test-Path -LiteralPath $LabRoot) { throw "$LabRoot already exists. No changes made." }
$existing = @((Get-LocalUser).Name) + @((Get-LocalGroup).Name)
foreach ($role in $Roles) {
    if ("Lab$role" -in $existing -or "Clinic_$role" -in $existing) {
        throw "A lab name for $role is already in use. No changes made."
    }
}
foreach ($folder in $Folders) {
    if (-not (Test-Path -LiteralPath "$PSScriptRoot\data\$folder.txt" -PathType Leaf)) {
        throw "Missing sample for $folder"
    }
}
Write-Host "Creates four local accounts, four groups and $LabRoot on $env:COMPUTERNAME."
if ((Read-Host 'After taking a disposable VM snapshot, type CREATE to proceed') -cne 'CREATE') {
    Write-Host 'Canceled. No changes made.'
    return
}

# Grant access through role groups. No employee is a machine administrator.
$usersGroup = Get-LocalGroup -SID 'S-1-5-32-545'
$groups = @{}
foreach ($role in $Roles) {
    $password = Read-Host "Choose a unique temporary password for Lab$role" -AsSecureString
    try {
        $account = New-LocalUser -Name "Lab$role" -Password $password -Description 'Clinic training VM'
    } finally {
        $password.Dispose()
    }
    $groups[$role] = New-LocalGroup -Name "Clinic_$role" -Description 'Clinic training VM'
    Add-LocalGroupMember -Group $groups[$role] -Member $account
    if ($account.SID.Value -notin @((Get-LocalGroupMember -Group $usersGroup) | ForEach-Object { $_.SID.Value })) {
        Add-LocalGroupMember -Group $usersGroup -Member $account
    }
}

function New-LabDirectory {
    param([string]$Path, $Row)
    $dir = New-Item -Path $Path -ItemType Directory
    # Build a fresh DACL only for the directory we just created.
    $acl = [System.Security.AccessControl.DirectorySecurity]::new()
    $acl.SetAccessRuleProtection($true, $false)
    foreach ($sid in @('S-1-5-18', 'S-1-5-32-544')) {
        $acl.AddAccessRule((New-LabRule -Sid $sid -Level Admin))
    }
    foreach ($role in $Roles) {
        if ($null -eq $Row) {
            $acl.AddAccessRule((New-LabRule -Sid $groups[$role].SID -Level Read -ThisFolderOnly))
        } elseif ($Row.$role -ne 'None') {
            $acl.AddAccessRule((New-LabRule -Sid $groups[$role].SID -Level $Row.$role))
        }
    }
    Set-Acl -LiteralPath $dir.FullName -AclObject $acl
}

New-LabDirectory -Path $LabRoot
foreach ($row in $Policy) {
    $folder = $row.Folder
    $path = Join-Path $LabRoot $folder
    New-LabDirectory -Path $path -Row $row
    # Create a new file so it inherits the permissions of the destination.
    $content = Get-Content -Raw -LiteralPath "$PSScriptRoot\data\$folder.txt"
    Set-Content -LiteralPath "$path\sample.txt" -Value $content -Encoding UTF8
}
Write-Host 'Setup complete. Run .\SecurityAudit.ps1 -Live in this same admin window.'
