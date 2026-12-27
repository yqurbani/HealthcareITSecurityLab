# Access control matrix

The policy in [data/policy.csv](data/policy.csv) drives setup, the audit and the account tests. Each standard local user belongs to a dedicated role group.

| Account | Local group | Patient records | Medical reports | Appointments | IT documentation |
| --- | --- | --- | --- | --- | --- |
| LabDoctor | Clinic_Doctor | ReadWrite | ReadWrite | Read | None |
| LabNurse | Clinic_Nurse | Read | Read | Read | None |
| LabReceptionist | Clinic_Receptionist | None | None | ReadWrite | None |
| LabITSupport | Clinic_ITSupport | None | None | None | ReadWrite |

## How the rules work

- **Read** grants Windows `ReadAndExecute`, including the ability to list the folder and open its sample file.
- **ReadWrite** adds `Write`. It lets the user edit file contents and create files. It does not explicitly grant deletion or permission changes.
- **None** means the role has no allow rule on this folder. Another group membership could still grant access. That is why each user also tests the sample files.

All role groups can list the lab root. Each department folder blocks inherited rules from its parent and passes its own rules down to its files. The local Administrators group and SYSTEM retain full control. LabITSupport is a standard employee account, separate from the administrator managing the VM.

## Interpreting the live report

A clean installation should produce 16 role rows and eight administrative rows. The audit compares group identifiers, allow rules, permission masks and inheritance scope. Unexpected identities, extra rules, changed rights or enabled inheritance need review. The report does not compute group membership or examine every file. A file with custom permissions can behave differently from its folder.

If an account test disagrees with the folder audit, inspect the sample file's Security tab and the account's group memberships. Check that the employee signed in again after any membership changes.
