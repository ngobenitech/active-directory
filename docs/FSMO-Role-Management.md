# FSMO Role Management

## Purpose

FSMO roles are special Active Directory roles required for domain and forest operations.

## Commands

Check FSMO role holders:

```cmd
netdom query fsmo
```

PowerShell alternative:

```powershell
Get-ADForest | Select-Object SchemaMaster, DomainNamingMaster
Get-ADDomain | Select-Object PDCEmulator, RIDMaster, InfrastructureMaster
```

## Roles

| Role | Scope | Purpose |
|---|---|---|
| Schema Master | Forest | Controls schema updates |
| Domain Naming Master | Forest | Controls domain add/remove operations |
| PDC Emulator | Domain | Time sync, password changes, lockouts |
| RID Master | Domain | Allocates RID pools |
| Infrastructure Master | Domain | Updates cross-domain references |

## Validation Evidence

- Screenshot or text output of `netdom query fsmo`.
- Note which server owns each role.
- Confirm time synchronization source using `w32tm /query /status`.
