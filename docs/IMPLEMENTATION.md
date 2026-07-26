# Implementation Summary

## Domain Controller Deployment

Windows Server 2022 was installed in Oracle VirtualBox and renamed to `DC01`.

```text
IP address: 192.168.10.10
Subnet mask: 255.255.255.0
Domain: corp.local
```

Active Directory Domain Services and DNS were installed, and DC01 was promoted as the first domain controller.

## Client Deployment

The Windows client was named `PC01` and configured as follows:

```text
IP address: 192.168.10.20
Subnet mask: 255.255.255.0
DNS server: 192.168.10.10
```

PC01 was successfully joined to `corp.local`.

## Active Directory Structure

The following organisational units were created:

```text
Corp-Users
IT
HR
Finance
Workstations
```

The PC01 computer account was moved into the Workstations OU. A test user named `tuser` was created in the IT OU.

## Security Group and File Share

The global security group `GG_IT_Users` was created, and `tuser` was added to it.

The following share was configured:

```text
\\dc01\IT-Share
```

Access was controlled with Active Directory group membership, SMB share permissions, and NTFS permissions.

## Group Policy

The following GPOs were configured:

```text
CORP - Disable Control Panel
CORP - Map IT Share Drive
CORP - Windows LAPS
```

## Windows LAPS

The Active Directory schema was extended for Windows LAPS. Permissions were configured so managed computers could update their own LAPS attributes while authorised administrators could retrieve and reset passwords.

## Validation Commands

```powershell
Get-ADDomain
Get-ADForest
Get-ADComputer
Get-ADUser
Get-ADGroupMember
Get-GPInheritance
gpupdate /force
gpresult /r
Resolve-DnsName
nltest /dsgetdc:corp.local
Get-LapsADPassword
```
