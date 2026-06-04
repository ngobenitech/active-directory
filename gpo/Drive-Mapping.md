# Drive Mapping GPO

## Design

Use Group Policy Preferences under User Configuration.

| Drive | Path | Target Group |
|---|---|---|
| H: | `\\DC01\Home$\%USERNAME%` | All domain users |
| S: | `\\DC01\Shared$` | Department users |

## Targeting

Use item-level targeting for department groups, for example:

- `GG-HR-Users`
- `GG-Finance-Users`
- `GG-IT-Helpdesk`

## Validation

```cmd
gpupdate /force
gpresult /h C:\Temp\gpresult.html
```

Confirm mapped drive appears in File Explorer.
