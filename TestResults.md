# Windows access test log

**Status • Not run.** This worksheet is for live VM observations only. The demo has separate [sample results](examples/SecurityAudit.csv).

Run the [role test](Test-RoleAccess.ps1) once under each standard account. For each row, enter the observed permission and the result from the command. Leave untested rows marked as pending. Record an error if the script stopped.

| Role | Folder | Expected | Observed | Result |
| --- | --- | --- | --- | --- |
| Doctor | PatientRecords | ReadWrite | — | Pending |
| Doctor | MedicalReports | ReadWrite | — | Pending |
| Doctor | Appointments | Read | — | Pending |
| Doctor | ITDocumentation | None | — | Pending |
| Nurse | PatientRecords | Read | — | Pending |
| Nurse | MedicalReports | Read | — | Pending |
| Nurse | Appointments | Read | — | Pending |
| Nurse | ITDocumentation | None | — | Pending |
| Receptionist | PatientRecords | None | — | Pending |
| Receptionist | MedicalReports | None | — | Pending |
| Receptionist | Appointments | ReadWrite | — | Pending |
| Receptionist | ITDocumentation | None | — | Pending |
| ITSupport | PatientRecords | None | — | Pending |
| ITSupport | MedicalReports | None | — | Pending |
| ITSupport | Appointments | None | — | Pending |
| ITSupport | ITDocumentation | ReadWrite | — | Pending |

## Run notes

- Test date and Windows edition
- Number of cases completed, passed and still under review
- Any unexpected access, its cause and the result after retesting
- Optional event evidence including event ID, role, requested access and outcome

Update the status above when you record your results. Omit passwords, machine names, account identifiers and raw event logs.
