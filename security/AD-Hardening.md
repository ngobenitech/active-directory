# Active Directory Hardening Baseline

## Objective
Apply and verify baseline controls for identity security, authentication hardening, audit visibility, and privileged access reduction.

## Baseline Change Log

| Date | Control Area | Change | Validation |
|---|---|---|---|
| 2026-06-03 | Built-in accounts | Guest disabled, Administrator renamed | Get-ADUser output |
| 2026-06-03 | Password/account lockout | 14-char password, 5 attempt lockout | net accounts / Get-ADDefaultDomainPasswordPolicy |
| 2026-06-03 | NTLM/LM | LM/NTLMv1 disabled | LmCompatibilityLevel = 5 |
| 2026-06-03 | SMB | SMB signing required | Get-SmbServerConfiguration |
| 2026-06-03 | PowerShell | Script block/module/transcription logging enabled | Registry + event logs |
| 2026-06-03 | Auditing | Account logon, account management, policy change enabled | auditpol output |

## Controls and Implementation

| Control | Implementation | Verification Command | Evidence |
|---|---|---|---|
| Disable Guest | Disable-ADAccount Guest | Get-ADUser Guest -Properties Enabled | screenshots/Guest-Disabled.png |
| Rename Administrator | Rename-ADObject built-in RID 500 account | Get-ADUser -Filter 'SID -like "*-500"' | screenshots/Admin-Renamed.png |
| Password Policy | Default Domain Policy | Get-ADDefaultDomainPasswordPolicy | evidence/sample-outputs/password-policy.txt |
| Account Lockout | 5 failed attempts, 15 minute duration | net accounts | screenshots/Lockout-Test.png |
| NTLMv1 Disabled | LmCompatibilityLevel = 5 | Get-ItemProperty HKLM:\...\Lsa | evidence/sample-outputs/ntlm-settings.txt |
| SMB Signing | RequireSecuritySignature = True | Get-SmbServerConfiguration | evidence/sample-outputs/smb-signing.txt |
| Audit Policy | Advanced Audit Policy | auditpol /get /category:* | evidence/sample-outputs/auditpol-all.txt |
| PowerShell Logging | Script block, module, transcription | Registry + Event ID 4104 | screenshots/PowerShell-4104.png |
| Privileged Group Review | Export membership | Get-ADGroupMember | evidence/sample-outputs/privileged-groups.csv |

## Implementation Commands

### Built-In Account Hardening

```powershell
Import-Module ActiveDirectory

# Disable Guest account
Disable-ADAccount -Identity 'Guest'

# Rename built-in Administrator account by RID 500 lookup
$BuiltinAdmin = Get-ADUser -Filter "SID -like '*-500'"
Rename-ADObject -Identity $BuiltinAdmin.DistinguishedName -NewName 'CORP-BreakGlass-Admin'
Set-ADUser -Identity $BuiltinAdmin.SamAccountName -Description 'Renamed built-in Administrator account; monitored and restricted.'

# Validate
Get-ADUser -Filter "SID -like '*-500'" -Properties Enabled,Description,SID |
  Select-Object Name,SamAccountName,Enabled,SID,Description
Get-ADUser Guest -Properties Enabled | Select-Object Name,Enabled
```

### Password and Lockout Policy

```powershell
Set-ADDefaultDomainPasswordPolicy -Identity 'corp.local' `
  -MinPasswordLength 14 `
  -ComplexityEnabled $true `
  -PasswordHistoryCount 24 `
  -MaxPasswordAge (New-TimeSpan -Days 90) `
  -LockoutThreshold 5 `
  -LockoutDuration (New-TimeSpan -Minutes 15) `
  -LockoutObservationWindow (New-TimeSpan -Minutes 15)

Get-ADDefaultDomainPasswordPolicy -Identity 'corp.local' |
  Select-Object MinPasswordLength,ComplexityEnabled,PasswordHistoryCount,MaxPasswordAge,LockoutThreshold,LockoutDuration

net accounts
```

### NTLM and LM Hardening

```powershell
# LmCompatibilityLevel 5 = Send NTLMv2 response only. Refuse LM and NTLM.
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' `
  -Name 'LmCompatibilityLevel' -PropertyType DWord -Value 5 -Force

Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Name 'LmCompatibilityLevel'
```

### SMB Signing Verification

```powershell
Set-SmbServerConfiguration -RequireSecuritySignature $true -EnableSecuritySignature $true -Force
Get-SmbServerConfiguration |
  Select-Object EnableSMB1Protocol,EnableSMB2Protocol,EnableSecuritySignature,RequireSecuritySignature,EncryptData
```

### Advanced Audit Policy

```powershell
auditpol /set /subcategory:'Credential Validation' /success:enable /failure:enable
auditpol /set /subcategory:'Kerberos Authentication Service' /success:enable /failure:enable
auditpol /set /subcategory:'User Account Management' /success:enable /failure:enable
auditpol /set /subcategory:'Security Group Management' /success:enable /failure:enable
auditpol /set /subcategory:'Audit Policy Change' /success:enable /failure:enable
auditpol /set /subcategory:'Logon' /success:enable /failure:enable
auditpol /set /subcategory:'Special Logon' /success:enable /failure:enable

auditpol /get /category:* > evidence/sample-outputs/auditpol-all.txt
```

Key event IDs to capture:

| Event ID | Meaning |
|---:|---|
| 4624 | Successful logon |
| 4625 | Failed logon |
| 4720 | User account created |
| 4722 | User account enabled |
| 4725 | User account disabled |
| 4726 | User account deleted |
| 4728 | Member added to privileged/global group |
| 4732 | Member added to local group |
| 4738 | User account changed |
| 4740 | Account locked out |
| 4739 | Domain policy changed |
| 4719 | Audit policy changed |
| 4104 | PowerShell script block logging |

### PowerShell Logging

```powershell
$Base = 'HKLM:\Software\Policies\Microsoft\Windows\PowerShell'
New-Item "$Base\ScriptBlockLogging" -Force | Out-Null
New-ItemProperty "$Base\ScriptBlockLogging" -Name EnableScriptBlockLogging -Value 1 -PropertyType DWord -Force

New-Item "$Base\ModuleLogging\ModuleNames" -Force | Out-Null
New-ItemProperty "$Base\ModuleLogging" -Name EnableModuleLogging -Value 1 -PropertyType DWord -Force
New-ItemProperty "$Base\ModuleLogging\ModuleNames" -Name '*' -Value '*' -PropertyType String -Force

New-Item "$Base\Transcription" -Force | Out-Null
New-ItemProperty "$Base\Transcription" -Name EnableTranscripting -Value 1 -PropertyType DWord -Force
New-ItemProperty "$Base\Transcription" -Name OutputDirectory -Value 'C:\PS-Transcripts' -PropertyType String -Force

Get-WinEvent -LogName 'Microsoft-Windows-PowerShell/Operational' -MaxEvents 10 |
  Select-Object TimeCreated,Id,Message
```

## Privileged Group Review

```powershell
$PrivilegedGroups = @(
  'Domain Admins',
  'Enterprise Admins',
  'Schema Admins',
  'Administrators',
  'Account Operators',
  'Server Operators',
  'Backup Operators',
  'Group Policy Creator Owners'
)

$PrivilegedGroups | ForEach-Object {
  Get-ADGroupMember $_ -Recursive | Select-Object @{Name='Group';Expression={$_}},Name,SamAccountName,objectClass
} | Export-Csv 'evidence/sample-outputs/privileged-groups.csv' -NoTypeInformation
```

## Validation Standard

A control is not marked complete until all three exist:

1. Implementation command or GPO path.
2. Verification command output.
3. Screenshot or exported evidence file.

No placeholder evidence should be accepted in final submission.
