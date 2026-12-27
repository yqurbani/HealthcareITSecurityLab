# Shared settings. Only use the fixed lab location in a disposable Windows VM.
$LabRoot = 'C:\HealthcareLab'
$Roles = @('Doctor', 'Nurse', 'Receptionist', 'ITSupport')
$Folders = @('PatientRecords', 'MedicalReports', 'Appointments', 'ITDocumentation')
$Policy = @(Import-Csv -LiteralPath (Join-Path $PSScriptRoot 'data/policy.csv'))

# Only allow known folder names, role names and permission levels.
if ($Policy.Count -ne 4) { throw 'Expected four policy rows.' }
foreach ($folderName in $Folders) {
    $rows = @($Policy | Where-Object { $_.Folder -ceq $folderName })
    if ($rows.Count -ne 1) { throw "Missing or duplicate policy for $folderName" }
    foreach ($roleName in $Roles) {
        if ($rows[0].$roleName -cnotin @('None', 'Read', 'ReadWrite')) {
            throw "Unknown permission for $roleName in $folderName"
        }
    }
}

function New-LabRule {
    param(
        [System.Security.Principal.SecurityIdentifier]$Sid,
        [string]$Level,
        [switch]$ThisFolderOnly
    )
    $rights = switch ($Level) {
        'Read'      { 'ReadAndExecute' }
        'ReadWrite' { 'ReadAndExecute, Write' }
        'Admin'     { 'FullControl' }
        default     { throw "Unexpected rule level $Level" }
    }
    $scope = if ($ThisFolderOnly) { 'None' } else { 'ContainerInherit, ObjectInherit' }
    return [System.Security.AccessControl.FileSystemAccessRule]::new(
        $Sid, [System.Security.AccessControl.FileSystemRights]$rights,
        [System.Security.AccessControl.InheritanceFlags]$scope,
        [System.Security.AccessControl.PropagationFlags]::None,
        [System.Security.AccessControl.AccessControlType]::Allow
    )
}
