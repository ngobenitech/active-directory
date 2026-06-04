# Account Lockout Policy

| Setting | Value |
|---|---|
| Account lockout threshold | 5 invalid attempts |
| Account lockout duration | 15 minutes |
| Reset account lockout counter | 15 minutes |

## Test

1. Attempt bad password sign-ins for a test user.
2. Run:

```powershell
Search-ADAccount -LockedOut -UsersOnly
```

3. Confirm the user appears as locked out.
