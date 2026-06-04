# Lab Validation Report

## Summary

This report tracks whether the Active Directory Enterprise Operations Lab was successfully built, automated, secured, and validated.

## Validation Results

| Test ID | Test | Evidence File | Result | Notes |
|---|---|---|---|---|
| VAL-001 | Domain controller promoted | screenshots/DC01-Server-Manager.png | Pending | AD DS installed |
| VAL-002 | DNS resolves domain | logs/nslookup-corp-local.txt | Pending | Should resolve to DC IP |
| VAL-003 | Client joined domain | screenshots/Domain-Join-Success.png | Pending | Windows client joined corp.local |
| VAL-004 | Bulk users created | screenshots/PowerShell-BulkUsers.png | Pending | Users from CSV visible in ADUC |
| VAL-005 | GPOs linked | screenshots/GPMC-Linked-GPOs.png | Pending | Baseline GPOs linked |
| VAL-006 | GPO applies to client | reports/gpresult.html | Pending | GPO appears in applied list |
| VAL-007 | Locked account detected | logs/LockedAccounts.csv | Pending | Search-ADAccount detects lockout |
| VAL-008 | FSMO roles verified | logs/fsmo-roles.txt | Pending | netdom query fsmo output |
| VAL-009 | AD health checked | logs/dcdiag.txt | Pending | No critical failures |
| VAL-010 | Replication checked | logs/repadmin-replsummary.txt | Pending | Required for multi-DC lab |

## Recruiter Notes

This lab demonstrates repeatable operational work, not just GUI clicking. The strongest evidence is a combination of script output, ADUC/GPMC screenshots, command-line validation, and written failure recovery notes.
