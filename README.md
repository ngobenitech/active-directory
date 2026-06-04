# Active Directory Enterprise Operations Lab

![Lab Status](https://img.shields.io/badge/status-recruiter--ready-brightgreen)
![PowerShell](https://img.shields.io/badge/PowerShell-automation-blue)
![Windows Server](https://img.shields.io/badge/Windows%20Server-AD%20DS-lightgrey)

## Executive Summary

This repository documents a practical Active Directory enterprise operations lab focused on Windows Server administration, identity management, Group Policy, DNS/DHCP, automation, security hardening, validation, and failure recovery.

The goal is not to show that a domain controller can be installed. The goal is to prove operational capability: building, managing, validating, troubleshooting, and securing a Windows domain environment using repeatable documentation and PowerShell automation.

## Lab Objectives

- Deploy a Windows Server Active Directory domain environment.
- Create a structured OU model for users, computers, servers, service accounts, and disabled objects.
- Automate bulk user provisioning, reporting, lockout checks, password resets, and inactive account handling.
- Configure and document enterprise-style Group Policy settings.
- Validate DNS, DHCP, authentication, SYSVOL, logon, and GPO processing.
- Simulate realistic failures and document recovery steps.
- Apply security hardening controls aligned with least privilege principles.
- Produce recruiter-visible evidence through scripts, screenshots, reports, and validation notes.

## Environment

| Component | Example Configuration |
|---|---|
| Hypervisor | VirtualBox / VMware / Hyper-V |
| Domain Controller | Windows Server 2019/2022 |
| Client | Windows 10/11 Enterprise |
| Domain | corp.local |
| DC Hostname | DC01 |
| Client Hostname | WIN11-CLIENT01 |
| Network | 192.168.10.0/24 |
| DC IP | 192.168.10.10 |
| DNS | DC01 / 192.168.10.10 |
| DHCP Scope | 192.168.10.100 - 192.168.10.200 |

## Repository Structure

```text
active-directory-enterprise-operations-lab/
├── README.md
├── architecture/
│   ├── Network-Topology.md
│   └── OU-Design.md
├── csv/
│   └── Users.csv
├── docs/
│   ├── Build-Guide.md
│   ├── FSMO-Role-Management.md
│   ├── Backup-Restore-Procedure.md
│   ├── Replication-Troubleshooting.md
│   ├── validation/
│   │   └── Validation-Checklist.md
│   └── failure-scenarios/
│       ├── DNS-Failure-Recovery.md
│       ├── Domain-Join-Failure.md
│       ├── GPO-Not-Applying.md
│       └── Replication-Failure.md
├── gpo/
│   ├── Account-Lockout-Policy.md
│   ├── Audit-Policy.md
│   ├── Drive-Mapping.md
│   ├── Password-Policy.md
│   ├── Security-Baseline-GPO.md
│   └── USB-Restriction.md
├── powershell/
│   ├── Add-UsersAndGroups.ps1
│   ├── Audit-LockedAccounts.ps1
│   ├── Configure-GPOs.ps1
│   ├── Create-ADForest.ps1
│   ├── Disable-InactiveUsers.ps1
│   ├── Export-ADUsers.ps1
│   ├── Reset-UserPasswords.ps1
│   └── Test-ADHealth.ps1
├── reports/
│   └── Lab-Validation-Report.md
├── security/
│   ├── AD-Hardening.md
│   ├── Delegation-Least-Privilege.md
│   └── LAPS-Implementation.md
└── screenshots/
    └── Screenshot-Evidence-Checklist.md
```

## How To Use This Repository

1. Build the Windows Server and Windows client virtual machines.
2. Configure static IP and DNS on the domain controller.
3. Run `powershell/Create-ADForest.ps1` as Administrator on the future domain controller.
4. Reboot the server after AD DS promotion.
5. Run `powershell/Add-UsersAndGroups.ps1` to create OUs, groups, users, and service accounts.
6. Run `powershell/Configure-GPOs.ps1` to create documented GPOs.
7. Join the Windows client to the domain.
8. Validate using `powershell/Test-ADHealth.ps1` and the checklist under `docs/validation/`.
9. Capture screenshots listed in `screenshots/Screenshot-Evidence-Checklist.md`.
10. Document any failures and recovery steps under `docs/failure-scenarios/`.

## Key Skills Demonstrated

- Active Directory Domain Services administration
- OU and group design
- PowerShell automation
- Bulk identity provisioning
- Group Policy creation and validation
- DNS and domain join troubleshooting
- AD backup and recovery planning
- FSMO role verification
- Replication health checks
- Security hardening and least privilege delegation
- Operational documentation

## Recruiter Evidence

This repository is designed to show more than screenshots. It includes:

- Actual PowerShell scripts with parameters, validation, logging, and error handling.
- CSV input data for repeatable user creation.
- Build and validation documentation.
- GPO policy documentation.
- Failure scenarios with symptoms, root cause, investigation, resolution, and validation.
- Security hardening notes and least privilege model.
- A validation report template that connects evidence to business outcomes.

## Important Note

Screenshots must be captured from your own lab and added to the `screenshots/` directory. Do not use fake screenshots. Recruiters can usually tell when evidence is generic.

## Security Evidence Upgrade

This version includes expanded, employer-grade security documentation and automation:

- `powershell/Configure-WindowsLAPS.ps1` - Windows LAPS schema, delegation, GPO registry settings, and logging.
- `powershell/Delegate-LeastPrivilege.ps1` - Helpdesk delegation using `dsacls`, with positive and negative validation tests.
- `powershell/Invoke-ADHardeningBaseline.ps1` - AD hardening implementation and evidence export.
- `security/LAPS-Implementation.md` - Exact GPO paths, registry values, validation commands, and event IDs.
- `security/Delegation-Least-Privilege.md` - Delegation commands, allowed actions, blocked actions, and evidence requirements.
- `security/AD-Hardening.md` - Baseline change log, verification commands, audit policy, SMB/NTLM validation, and event IDs.

Evidence placeholders are intentionally labelled as templates. Replace them with real command output and screenshots from the lab before presenting the repository to employers.


## v4 recruiter evidence upgrade

This version adds strict LAPS evidence requirements:

- OS prerequisite enforcement for Windows LAPS.
- `Capture-LAPS-Evidence.ps1` to collect real validation logs.
- Required screenshot checklist for LAPS GPO, delegation, Event ID 10018, and negative access test.
- Backup/restore and replication failure scenario for LAPS password metadata.

Before using this repo in job applications, replace all `*-REAL-OUTPUT-REQUIRED.txt` files with real command output from your lab.
