# Windows LAPS Implementation

## Objective
Deploy Windows LAPS to reduce local administrator password reuse and limit lateral movement risk if one workstation is compromised.

## Lab Scope

| Item | Value |
|---|---|
| Domain | corp.local |
| Target OU | OU=Workstations,OU=Corp,DC=corp,DC=local |
| GPO | SEC-Windows-LAPS-Workstations |
| Managed account | Built-in local Administrator or renamed local admin |
| Password length | 16 characters |
| Password age | 30 days |
| Backup directory | Active Directory |
| Authorized readers | GG-IT-Helpdesk-LAPS-Readers |

## Prerequisites

Run from a domain controller or admin workstation with RSAT and domain admin rights for schema/delegation tasks.

```powershell
# Confirm OS build and AD module availability
Get-ComputerInfo | Select-Object WindowsProductName, OsVersion
Get-Module -ListAvailable ActiveDirectory, LAPS

# Install RSAT / LAPS management tooling where required
Install-WindowsFeature -Name RSAT-AD-PowerShell -IncludeAllSubFeature
Install-WindowsFeature -Name RSAT-LAPS

# Windows 10/11 RSAT alternative
Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0
```

## Schema Preparation

```powershell
Import-Module LAPS
Update-LapsADSchema

# Confirm Windows LAPS attributes exist
Get-ADObject -SearchBase (Get-ADRootDSE).SchemaNamingContext `
  -LDAPFilter '(lDAPDisplayName=msLAPS-Password)' `
  -Properties lDAPDisplayName
```

## OU Permission Delegation

```powershell
$WorkstationsOU = 'OU=Workstations,OU=Corp,DC=corp,DC=local'
$ReadersGroup   = 'GG-IT-Helpdesk-LAPS-Readers'

# Allow computers to update their own LAPS password attributes
Set-LapsADComputerSelfPermission -Identity $WorkstationsOU

# Allow approved helpdesk group to read LAPS passwords
Set-LapsADReadPasswordPermission -Identity $WorkstationsOU -AllowedPrincipals $ReadersGroup

# Optional: allow password expiration/reset by senior admins
Set-LapsADResetPasswordPermission -Identity $WorkstationsOU -AllowedPrincipals 'GG-IT-Server-Admins'
```

## GPO Configuration

Create and link a GPO to the workstation OU.

```powershell
Import-Module GroupPolicy

$GpoName = 'SEC-Windows-LAPS-Workstations'
$OuDn    = 'OU=Workstations,OU=Corp,DC=corp,DC=local'

New-GPO -Name $GpoName -Comment 'Windows LAPS baseline for workstation local admin password rotation'
New-GPLink -Name $GpoName -Target $OuDn -LinkEnabled Yes

# Policy path: Computer Configuration > Administrative Templates > System > LAPS
Set-GPRegistryValue -Name $GpoName -Key 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS' -ValueName 'BackupDirectory' -Type DWord -Value 2
Set-GPRegistryValue -Name $GpoName -Key 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS' -ValueName 'PasswordAgeDays' -Type DWord -Value 30
Set-GPRegistryValue -Name $GpoName -Key 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS' -ValueName 'PasswordLength' -Type DWord -Value 16
Set-GPRegistryValue -Name $GpoName -Key 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS' -ValueName 'PasswordComplexity' -Type DWord -Value 4
Set-GPRegistryValue -Name $GpoName -Key 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS' -ValueName 'PostAuthenticationActions' -Type DWord -Value 1
Set-GPRegistryValue -Name $GpoName -Key 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS' -ValueName 'PostAuthenticationResetDelay' -Type DWord -Value 8
```

## Client-Side Validation

Run on a domain-joined workstation in the linked OU.

```powershell
gpupdate /force
Get-ChildItem 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS'
Get-WinEvent -LogName 'Microsoft-Windows-LAPS/Operational' -MaxEvents 20 |
  Select-Object TimeCreated, Id, ProviderName, Message
```

Expected useful event IDs:

| Event ID | Meaning |
|---:|---|
| 10003 | LAPS policy processing succeeded |
| 10018 | Password was successfully updated in Active Directory |
| 10021 | Password read/authentication action occurred |

## Domain-Side Validation

```powershell
# Confirm password metadata exists without exposing password unnecessarily
Get-ADComputer -Identity 'PC01' -Properties msLAPS-PasswordExpirationTime |
  Select-Object Name, msLAPS-PasswordExpirationTime

# Authorized read test
Get-LapsADPassword -Identity 'PC01' -AsPlainText

# Force rotation test
Reset-LapsPassword -Identity 'PC01'
```

## Negative Access Test

Test using a normal domain user who is not in `GG-IT-Helpdesk-LAPS-Readers`.

```powershell
runas /user:corp\standard.user powershell
Get-LapsADPassword -Identity 'PC01' -AsPlainText
```

Expected result: access denied / insufficient rights.

## Evidence To Capture

| Evidence File | What It Proves |
|---|---|
| screenshots/LAPS-GPO-Settings.png | Exact LAPS GPO configuration |
| screenshots/LAPS-Delegation.png | Read/reset delegation assigned to groups |
| screenshots/LAPS-Event-10018.png | Client successfully rotated password |
| evidence/sample-outputs/laps-validation.txt | Commands proving AD password retrieval/metadata |
| evidence/sample-outputs/laps-negative-test.txt | Unauthorized user cannot read password |

## Sample Validation Output

```text
ComputerName : PC01
DistinguishedName : CN=PC01,OU=Workstations,OU=Corp,DC=corp,DC=local
ExpirationTimestamp : 2026-07-03 09:30:00
Source : EncryptedPassword
AuthorizedReader : CORP\GG-IT-Helpdesk-LAPS-Readers
Result : PASS
```


## Final Evidence Requirements Before Recruiter Review

This document is not complete until the following real lab evidence exists in the repository:

| Evidence File | Required Command or Source | Status |
|---|---|---|
| `evidence/sample-outputs/laps-validation.txt` | `Get-LapsADPassword -Identity PC01 -AsPlainText \| Format-List` | Replace template with real output |
| `evidence/sample-outputs/laps-client-events.txt` | `Get-WinEvent -LogName 'Microsoft-Windows-LAPS/Operational' -MaxEvents 5 \| Format-List` | Replace template with real output |
| `evidence/sample-outputs/laps-negative-test.txt` | Unauthorized user attempts `Get-LapsADPassword` | Must show access denied |
| `screenshots/LAPS-GPO-Settings.png` | Group Policy Management Editor | Must show actual GPO settings |
| `screenshots/LAPS-Event-10018.png` | Event Viewer | Must show Event ID 10018 with timestamp |

### OS Prerequisite Enforcement

```powershell
if ([Environment]::OSVersion.Version.Major -lt 10) {
    throw 'Windows 10/Server 2019+ required for Windows LAPS.'
}
```

### Evidence Capture Script

Run:

```powershell
.\evidence\commands\Capture-LAPS-Evidence.ps1 -ComputerName PC01
```

### Publishing Safety

Never publish the plaintext LAPS password. Redact the password value but keep the computer name, timestamp, source, and success/failure fields visible.

### Backup/Restore and Replication Failure Scenario

See: `docs/failure-scenarios/LAPS-Backup-Restore-And-Replication-Risk.md`
