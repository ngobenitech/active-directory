# Audit Policy

## Events To Audit

| Category | Setting |
|---|---|
| Account Logon | Success and Failure |
| Account Management | Success and Failure |
| Logon/Logoff | Success and Failure |
| Policy Change | Success and Failure |
| Directory Service Access | Failure |

## Validation

Use Event Viewer:

```text
Windows Logs > Security
```

Look for failed logon, lockout, and account management events.
