# Healthcare IT Security Lab

**Windows · PowerShell · NTFS permissions · Least privilege**

A receptionist needs to update appointments. Can that same account open a patient record? This lab uses four fictional clinic roles to answer that question in two ways. A PowerShell audit checks folder permissions against a policy, and a separate test opens sample files under each employee account.

[Access policy](AccessControlMatrix.md) · [Example audit](examples/SecurityAudit.csv) · [Windows setup](docs/WindowsLab.md) · [Test log](TestResults.md)

## Try the demo

From the extracted repository folder, open PowerShell and run the following command. The demo uses synthetic CSV data, requires no administrator privileges and writes only a local report.

```powershell
.\SecurityAudit.ps1 -Demo | Where-Object Status -eq Review | Format-Table -AutoSize
```

The [demo inventory](examples/DemoInventory.csv) deliberately differs from [the policy](data/policy.csv) in two of 16 cases.

| Folder | Role | Expected | Observed | Why review it? |
| --- | --- | --- | --- | --- |
| PatientRecords | Receptionist | None | Read | Scheduling staff can see a clinical record. |
| MedicalReports | Nurse | Read | ReadWrite | A reviewer can edit a report. |

Open `reports/Demo-Audit.csv` to inspect all 16 comparisons. The two differences are examples, not findings from a live computer.

**Try a change.** In a local copy of the demo inventory, change the receptionist's PatientRecords entry to `None` and rerun the command. Only the nurse's mismatch should remain. Restore the original file before running the automated check.

## Run the Windows lab

Use a disposable, standalone Windows VM with an administrator account and a snapshot. Follow the [setup and testing guide](docs/WindowsLab.md) before running the provisioning script. The live lab starts with the intended permissions, so it should not reproduce the two simulated mistakes.

| Question | Tool | Evidence |
| --- | --- | --- |
| Which roles should have access? | [Policy matrix](AccessControlMatrix.md) | Four roles across four folders |
| What access rules are configured? | [SecurityAudit.ps1](SecurityAudit.ps1) with `-Live` | Local CSV with role and system checks |
| What can each account actually open? | [Test-RoleAccess.ps1](Test-RoleAccess.ps1) | Read and write checks on four files per account |
| How does a denied request appear in Windows? | [Optional logging exercise](docs/WindowsLab.md#inspect-a-denied-request) | Security event 4656 when failure auditing is configured |

## Check the demo

```powershell
.\tests\Test-Demo.ps1
```

The [Windows workflow](.github/workflows/demo.yml) parses the PowerShell scripts and compares the demo with the expected CSV on pushes and pull requests. It never provisions users or changes permissions. The [live test log](TestResults.md) is separate.

## Scope

All records are fictional. This exercise models a small local Windows environment. It does not establish HIPAA compliance, evaluate network shares or represent any healthcare organization's internal access policy.
