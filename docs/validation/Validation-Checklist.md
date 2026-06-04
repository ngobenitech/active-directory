# Validation Checklist

| Test | Command / Evidence | Expected Result | Status |
|---|---|---|---|
| Domain Controller reachable | `ping DC01` | Successful response | Pending |
| DNS resolves domain | `nslookup corp.local` | Resolves to DC IP | Pending |
| DC discovery works | `nltest /dsgetdc:corp.local` | Returns DC01 | Pending |
| AD health | `dcdiag /v` | No critical failures | Pending |
| Replication health | `repadmin /replsummary` | 0 fails in single/multi DC lab | Pending |
| FSMO roles visible | `netdom query fsmo` | Lists role holders | Pending |
| User creation | ADUC screenshot | CSV users created | Pending |
| GPO processing | `gpresult /h report.html` | Correct GPOs applied | Pending |
| Client joined | System properties screenshot | Domain: corp.local | Pending |
| Login test | Domain user login screenshot | User signs in successfully | Pending |
| Drive mapping | File Explorer screenshot | Mapped drive visible | Pending |
| Lockout test | `Search-ADAccount -LockedOut` | Locked account detected | Pending |
