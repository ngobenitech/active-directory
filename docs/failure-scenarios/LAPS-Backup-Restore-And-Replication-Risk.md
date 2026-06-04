# LAPS Backup, Restore, and Replication Risk Scenario

## Purpose
This scenario documents what can go wrong when Active Directory is restored or replication is delayed while Windows LAPS passwords are being rotated.

## Risk
Windows LAPS stores password metadata in Active Directory computer attributes. If a domain controller is restored from backup before the latest LAPS password update replicated, the restored directory may contain stale password metadata.

## Failure Conditions
- Client rotates local administrator password.
- Password update writes to one domain controller.
- Replication has not completed to all domain controllers.
- AD restore occurs from a backup that predates the password update.
- Helpdesk retrieves a stale LAPS password from AD.

## Business Impact
- Helpdesk cannot access the affected workstation with the password shown in AD.
- Incident response may be delayed during endpoint recovery.
- Audit trail may show mismatched password rotation timestamps.

## Validation Commands
```powershell
repadmin /showrepl
repadmin /replsummary
dcdiag /test:replications
Get-LapsADPassword -Identity PC01 -AsPlainText | Format-List
Get-ADComputer PC01 -Properties msLAPS-PasswordExpirationTime | Format-List Name,msLAPS-PasswordExpirationTime
```

## Recovery Actions
1. Confirm domain controller replication health.
2. Force replication if safe:
   ```powershell
   repadmin /syncall /AdeP
   ```
3. Trigger a password rotation on the affected computer:
   ```powershell
   Reset-LapsPassword -Identity PC01
   ```
4. Confirm Event ID 10018 on the client.
5. Re-read the password from AD after replication completes.

## Evidence Required
- `evidence/sample-outputs/laps-client-events.txt`
- `evidence/sample-outputs/repadmin-showrepl.txt`
- `screenshots/LAPS-Event-10018.png`
- `screenshots/Replication-Healthy-After-Recovery.png`

## Notes
Do not publish plaintext LAPS passwords publicly. Redact values while keeping timestamps, computer names, and success/failure status visible.
