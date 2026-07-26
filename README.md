# Active Directory Enterprise Home Lab

## Overview

This project documents the design, deployment, administration, and validation of a Windows Active Directory environment built in Oracle VirtualBox.

The lab demonstrates practical skills relevant to Desktop Support, Service Desk, Junior Systems Administration, and Windows Server support roles.

## Lab Environment

| Component | Configuration |
|---|---|
| Hypervisor | Oracle VirtualBox |
| Domain Controller | Windows Server 2022 |
| Client | Windows Enterprise |
| Domain | `corp.local` |
| Domain Controller | `DC01` |
| Domain Controller IP | `192.168.10.10` |
| Client Computer | `PC01` |
| Client IP | `192.168.10.20` |
| Client DNS | `192.168.10.10` |

## Architecture

```mermaid
flowchart LR
    HOST[Windows Host]
    DC[DC01<br/>Windows Server 2022<br/>192.168.10.10]
    PC[PC01<br/>Windows Client<br/>192.168.10.20]
    AD[Active Directory<br/>corp.local]
    DNS[DNS]
    GPO[Group Policy]
    SMB[IT-Share]
    LAPS[Windows LAPS]

    HOST --> DC
    HOST --> PC
    DC --> AD
    DC --> DNS
    DC --> GPO
    DC --> SMB
    DC --> LAPS
    PC --> DC
```

## Implemented Features

- Installed and configured Windows Server 2022 as `DC01`.
- Configured static IP address `192.168.10.10`.
- Installed Active Directory Domain Services and DNS.
- Created the `corp.local` forest and domain.
- Joined `PC01` to the domain.
- Created departmental organisational units.
- Created domain users and security groups.
- Moved `PC01` into the Workstations OU.
- Created and linked Group Policy Objects.
- Configured an SMB departmental share.
- Used group-based SMB and NTFS permissions.
- Automatically mapped the IT share as drive `I:`.
- Configured password and account lockout policy.
- Deployed Windows LAPS.
- Created a PowerShell Active Directory health-check script.
- Generated Group Policy HTML reports.
- Collected real command and screenshot evidence.

## Organisational Unit Structure

```text
corp.local
â”œâ”€â”€ Corp-Users
â”‚   â”œâ”€â”€ IT
â”‚   â”œâ”€â”€ HR
â”‚   â””â”€â”€ Finance
â””â”€â”€ Workstations
    â””â”€â”€ PC01
```

## Group Policy Objects

| GPO | Target | Purpose |
|---|---|---|
| CORP - Disable Control Panel | Corp-Users OU | Restricts access to Control Panel and Settings |
| CORP - Map IT Share Drive | Corp-Users OU | Maps `\\dc01\IT-Share` as drive `I:` |
| CORP - Windows LAPS | Workstations OU | Manages local administrator passwords securely |

## File Share

```text
Share name: IT-Share
UNC path: \\dc01\IT-Share
Mapped drive: I:
Security group: GG_IT_Users
```

## Windows LAPS

Windows LAPS was configured to:

- Back up local administrator passwords to Active Directory.
- Allow managed computers to update their own password attributes.
- Restrict password retrieval to authorised administrators.
- Apply policy through the Workstations OU.
- Manage the local administrator password on PC01.

LAPS passwords are not displayed in repository screenshots.

## PowerShell Automation

The project includes:

```text
powershell/Test-ADHealth.ps1
```

The script validates domain availability, services, OUs, users, groups, GPOs, the SMB share, and Windows LAPS.

## Evidence

### PC01 domain membership

![PC01 domain proof](evidence/screenshots/pc01/23-PC01-Hostname-Domain-Proof.png)

### Group Policy processing

![GPO update](evidence/screenshots/pc01/24-PC01-GPO-Update-Success.png)

### Applied Group Policy

![Applied GPOs](evidence/screenshots/pc01/25-PC01-GPResult-GPO-Proof.png)

### Mapped IT drive

![Mapped drive](evidence/screenshots/pc01/27-PC01-File-Explorer-Mapped-Drive.png)

### Windows LAPS permissions

![LAPS permissions](evidence/screenshots/laps/18-DC01-LAPS-OU-Permissions.png)

### Windows LAPS GPO link

![LAPS GPO](evidence/screenshots/laps/19-DC01-LAPS-GPO-Link-Proof.png)

### Protected LAPS retrieval

![LAPS retrieval](evidence/screenshots/laps/20-DC01-LAPS-Password-Retrieval.png)

### LAPS applied to PC01

![LAPS policy](evidence/screenshots/laps/21-PC01-LAPS-GPO-Applied.png)

## Skills Demonstrated

- Windows Server administration
- Active Directory Domain Services
- DNS configuration and troubleshooting
- Domain joining
- Organisational Unit management
- User and group administration
- Group Policy management
- SMB and NTFS permissions
- Drive mapping
- Windows LAPS
- PowerShell automation
- Technical troubleshooting
- Evidence collection and documentation

## Security Notice

This repository contains lab evidence only. Passwords, secrets, and sensitive LAPS credentials are intentionally excluded.
