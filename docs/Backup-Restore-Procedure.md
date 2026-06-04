# Active Directory Backup and Restore Procedure

## Backup Objective

Protect Active Directory by backing up system state on the domain controller.

## Backup Command

Install Windows Server Backup if required:

```powershell
Install-WindowsFeature Windows-Server-Backup
```

Run a system state backup:

```powershell
wbadmin start systemstatebackup -backupTarget:E: -quiet
```

## Restore Concepts

| Restore Type | Usage |
|---|---|
| Non-authoritative restore | Restore DC and allow replication partners to update it |
| Authoritative restore | Restore deleted AD objects and replicate restored version outward |

## Lab Validation

1. Create test OU `OU=RestoreTest`.
2. Run system state backup.
3. Delete test OU.
4. Document recovery plan.
5. Do not perform destructive restore on a production system.

## Evidence

- Backup command output.
- Windows Server Backup screenshot.
- Event Viewer backup success event.
