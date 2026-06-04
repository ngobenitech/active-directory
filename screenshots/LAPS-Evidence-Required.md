# Required LAPS Screenshot Evidence

These files must be captured from the actual lab and committed to GitHub. Do not submit blank placeholders.

| Filename | Must Prove | Acceptance Standard |
|---|---|---|
| `screenshots/LAPS-GPO-Settings.png` | Windows LAPS GPO registry/policy settings | Shows domain `corp.local`, GPO name, password length, complexity, age, post-authentication action |
| `screenshots/LAPS-Delegation.png` | Separate read/reset groups | Shows `GG-IT-LAPS-Readers` and `GG-IT-Server-Admins` delegated on workstation OU |
| `screenshots/LAPS-Event-10018.png` | Client rotated password successfully | Shows Event Viewer, `Microsoft-Windows-LAPS/Operational`, Event ID 10018, timestamp |
| `screenshots/LAPS-Negative-Test-AccessDenied.png` | Unauthorized user cannot read password | Shows failed `Get-LapsADPassword` attempt with access denied |
| `screenshots/LAPS-AD-Attributes.png` | LAPS attributes exist on computer object | Shows AD computer attributes or PowerShell output for PC01 |

Screenshot rules:
- Show actual lab hostnames such as `DC01` and `PC01`.
- Show domain context such as `corp.local`.
- Show the system date/time where possible.
- Redact plaintext local admin passwords before publishing publicly.
