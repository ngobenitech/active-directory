# Build Guide

## Phase 1: Prepare Server

1. Install Windows Server 2019/2022.
2. Rename server to `DC01`.
3. Configure static IP:
   - IP: `192.168.10.10`
   - Subnet: `255.255.255.0`
   - DNS: `192.168.10.10`
4. Install updates.

## Phase 2: Promote Domain Controller

Run PowerShell as Administrator:

```powershell
$Password = Read-Host "DSRM Password" -AsSecureString
.\powershell\Create-ADForest.ps1 -DomainName "corp.local" -NetbiosName "CORP" -SafeModeAdministratorPassword $Password
```

Reboot after promotion.

## Phase 3: Create OUs, Groups, and Users

```powershell
.\powershell\Add-UsersAndGroups.ps1 -CsvPath .\csv\Users.csv
```

## Phase 4: Configure GPOs

```powershell
.\powershell\Configure-GPOs.ps1
```

Then use Group Policy Management Console to verify links and configure settings documented under `/gpo`.

## Phase 5: Join Client

1. Set client DNS to `192.168.10.10`.
2. Join domain `corp.local`.
3. Reboot.
4. Sign in as a domain user.

## Phase 6: Validate

```powershell
.\powershell\Test-ADHealth.ps1
```

Capture screenshots listed in `/screenshots/Screenshot-Evidence-Checklist.md`.
