# Windows lab guide

## Prepare the VM

Use a disposable Windows 11 Pro VM with a local administrator account, an NTFS C drive and 64-bit Windows PowerShell 5.1. Use a standalone test machine with no organizational policies or real records. A hypervisor such as VirtualBox can host the VM.

1. Take a VM snapshot while signed in as the administrator. This is also the cleanup method.
2. Extract the repository to a new folder named `C:\ClinicProject` in the VM. Confirm that `README.md` sits directly inside it. Use a location where standard users can read the scripts but cannot change them.
3. Review the scripts. If Windows marks downloaded files as blocked, review their source before using the file Properties dialog to unblock trusted files. Follow local execution policy.
4. Open **Windows PowerShell** as administrator. Run these commands one at a time.

```powershell
Set-Location C:\ClinicProject
.\tests\Test-Demo.ps1
.\Setup-Lab.ps1
```

Setup checks for name collisions before prompting. Type `CREATE` only in the test VM. Choose a different temporary password for each account at the hidden prompts. Keep passwords out of the repository. Setup creates the [accounts and groups](../AccessControlMatrix.md), then creates four protected subfolders in `C:\HealthcareLab` with one fictional sample file each.

If setup stops partway through, restore the snapshot before retrying. The script deliberately refuses to reuse existing accounts, groups or lab directories.

## Inspect the configured permissions

In the same administrator window, run the live audit.

```powershell
.\SecurityAudit.ps1 -Live | Format-Table -AutoSize
```

Read `reports\Live-Audit.csv` and investigate any row marked `Review`. Each run replaces the previous report for that mode. Save a private copy before making changes if you want to compare results.

## Test the employee accounts

Sign in to Windows as each [lab user](../AccessControlMatrix.md) in turn, using the local account format `.\LabDoctor` for the first user. Open a normal, unelevated Windows PowerShell window.

```powershell
Set-Location C:\ClinicProject
.\Test-RoleAccess.ps1 | Format-Table -AutoSize
```

For each folder the script requests separate read and write handles on the existing `sample.txt`. It closes each handle without writing. An access denial counts as unavailable access. Other errors stop the test. This checks file opening only, not creation or deletion.

Record the four results for each account in the [test log](../TestResults.md) from the administrator session. A denied request passes when the policy expects no access. Only mark a row complete after observing it.

## Inspect a denied request

This optional step changes local audit settings inside the VM. Sign back in as the administrator.

1. Open `secpol.msc`. Under **Advanced Audit Policy Configuration → System Audit Policies → Object Access → Audit File System**, enable failure auditing.
2. Open **Properties → Security → Advanced → Auditing** on `C:\HealthcareLab\PatientRecords`. Add a failure auditing entry for the local `LabReceptionist` account. Apply it to this folder, subfolders and files. Select **List folder / read data** under advanced permissions.
3. Sign in as LabReceptionist and try to open `C:\HealthcareLab\PatientRecords\sample.txt`. Note the time and the actual outcome.
4. As administrator, open **Event Viewer → Windows Logs → Security**. Filter for event ID **4656**, then look for an audit failure matching the account, time and object path. A request can fail at a parent folder. Check the object name before drawing a conclusion.
5. Record a short, redacted observation. If an event is missing, verify both the audit policy and the object's auditing entry. Leave the event unverified until you see it.

## Finish

Save only sanitized notes outside the VM. Exclude raw event logs and live reports from public commits. Restore the clean VM snapshot to remove all lab accounts, files and audit changes.

## Microsoft references

- [Access control in Windows](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/access-control)
- [Get-Acl](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/get-acl?view=powershell-5.1)
- [Audit File System](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/audit-file-system)
- [Event 4656](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/auditing/event-4656)
