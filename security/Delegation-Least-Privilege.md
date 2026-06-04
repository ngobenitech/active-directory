# Delegation and Least Privilege Model

## Objective
Delegate routine support tasks without granting Domain Admin privileges. All access is assigned to security groups, never directly to users.

## Administrative Groups

| Group | Scope | Purpose |
|---|---|---|
| GG-IT-Helpdesk | Global | Reset passwords, unlock user accounts, read user properties |
| GG-IT-Workstation-Admins | Global | Local admin on workstations only |
| GG-IT-Server-Admins | Global | Server administration, no domain-wide admin by default |
| GG-HR-Share-RW | Global | HR file share read/write access |
| GG-Finance-Share-RW | Global | Finance file share read/write access |
| GG-IT-Helpdesk-LAPS-Readers | Global | Read Windows LAPS passwords for workstation OU |

## OU Targets

```text
OU=Users,OU=Corp,DC=corp,DC=local
OU=Workstations,OU=Corp,DC=corp,DC=local
OU=Servers,OU=Corp,DC=corp,DC=local
OU=Disabled Users,OU=Corp,DC=corp,DC=local
```

## Delegation Commands

### Create Groups

```powershell
Import-Module ActiveDirectory

$Groups = @(
  'GG-IT-Helpdesk',
  'GG-IT-Workstation-Admins',
  'GG-IT-Server-Admins',
  'GG-HR-Share-RW',
  'GG-Finance-Share-RW',
  'GG-IT-Helpdesk-LAPS-Readers'
)

foreach ($Group in $Groups) {
  if (-not (Get-ADGroup -Filter "Name -eq '$Group'" -ErrorAction SilentlyContinue)) {
    New-ADGroup -Name $Group -GroupScope Global -GroupCategory Security -Path 'OU=Groups,OU=Corp,DC=corp,DC=local'
  }
}
```

### Delegate Password Reset and Unlock Rights

```powershell
$UsersOU = 'OU=Users,OU=Corp,DC=corp,DC=local'
$HelpdeskGroup = 'CORP\GG-IT-Helpdesk'

# Reset password extended right
dsacls $UsersOU /G "$HelpdeskGroup:CA;Reset Password;user" /I:T

# Read/write lockoutTime so helpdesk can unlock accounts
dsacls $UsersOU /G "$HelpdeskGroup:RPWP;lockoutTime;user" /I:T

# Force password change at next logon by writing pwdLastSet
dsacls $UsersOU /G "$HelpdeskGroup:RPWP;pwdLastSet;user" /I:T

# Read common support attributes only
dsacls $UsersOU /G "$HelpdeskGroup:RP;telephoneNumber;user" /I:T
dsacls $UsersOU /G "$HelpdeskGroup:RP;department;user" /I:T
dsacls $UsersOU /G "$HelpdeskGroup:RP;title;user" /I:T
dsacls $UsersOU /G "$HelpdeskGroup:RP;manager;user" /I:T
```

### Delegate Workstation Join Rights

```powershell
$WorkstationsOU = 'OU=Workstations,OU=Corp,DC=corp,DC=local'
$HelpdeskGroup = 'CORP\GG-IT-Helpdesk'

# Allow creating/deleting computer objects only in Workstations OU
dsacls $WorkstationsOU /G "$HelpdeskGroup:CCDC;computer" /I:T

# Allow writing common computer attributes during domain join
dsacls $WorkstationsOU /G "$HelpdeskGroup:RPWP;description;computer" /I:T
```

## Verification Commands

```powershell
# Export ACLs for evidence
dsacls 'OU=Users,OU=Corp,DC=corp,DC=local' > evidence/sample-outputs/dsacls-users-ou.txt
dsacls 'OU=Workstations,OU=Corp,DC=corp,DC=local' > evidence/sample-outputs/dsacls-workstations-ou.txt

# Confirm helpdesk group membership
Get-ADGroupMember 'GG-IT-Helpdesk' |
  Select-Object Name, SamAccountName, objectClass |
  Export-Csv evidence/sample-outputs/helpdesk-members.csv -NoTypeInformation
```

## Positive Test Cases

Run as a helpdesk test user.

```powershell
# Expected: PASS
Set-ADAccountPassword -Identity 'jsmith' -Reset -NewPassword (ConvertTo-SecureString 'TempP@ssw0rd!2026' -AsPlainText -Force)
Set-ADUser -Identity 'jsmith' -ChangePasswordAtLogon $true
Unlock-ADAccount -Identity 'jsmith'
```

## Negative Test Cases

Run as the same helpdesk test user.

```powershell
# Expected: FAIL - helpdesk must not modify Domain Admins
Add-ADGroupMember -Identity 'Domain Admins' -Members 'jsmith'

# Expected: FAIL - helpdesk must not delete OUs
Remove-ADOrganizationalUnit -Identity 'OU=Servers,OU=Corp,DC=corp,DC=local' -Confirm:$false

# Expected: FAIL - helpdesk must not change GPOs
Set-GPRegistryValue -Name 'Default Domain Policy' -Key 'HKLM\Software\Test' -ValueName 'Test' -Type String -Value 'Fail'
```

Expected result for all negative tests: `Access is denied` or insufficient privileges.

## Evidence To Capture

| Evidence File | What It Proves |
|---|---|
| screenshots/Delegation-UsersOU.png | Delegated rights on Users OU |
| screenshots/Helpdesk-Reset-Password-Pass.png | Helpdesk can reset password |
| screenshots/Helpdesk-Domain-Admins-Fail.png | Helpdesk cannot escalate privileges |
| evidence/sample-outputs/dsacls-users-ou.txt | Delegation ACL export |
| evidence/sample-outputs/helpdesk-negative-tests.txt | Failed escalation attempts |

## Employer-Relevant Summary

This model demonstrates that support staff can perform day-to-day tasks without Domain Admin rights. The negative tests are mandatory because least privilege is only proven when unauthorized actions fail.
