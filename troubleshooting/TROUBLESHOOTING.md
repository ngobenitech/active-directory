# Troubleshooting

## PC01 Could Not Reach DC01

### Symptoms

```text
Destination host unreachable
DNS query timeout
Domain controller discovery failure
```

### Cause

DC01 and PC01 were temporarily connected to different VirtualBox network configurations.

### Resolution

Both lab adapters were connected to the same VirtualBox internal network.

```text
DC01: 192.168.10.10
PC01: 192.168.10.20
PC01 DNS: 192.168.10.10
```

Validation:

```powershell
ping 192.168.10.10
Resolve-DnsName dc01.corp.local -Server 192.168.10.10
nltest /dsgetdc:corp.local
```

## Windows Update Error 0x8024402C

DC01 initially had no default gateway or external route. A secondary VirtualBox NAT adapter was added for updates while the internal adapter remained dedicated to the domain lab.

## Windows LAPS Cmdlet Was Not Recognised

The LAPS module was unavailable before Windows Server updates were installed.

Validation:

```powershell
Get-Module -ListAvailable LAPS
Get-Command *Laps*
```

## gpresult Access Denied

Computer-scope policy results require an elevated PowerShell session. The command was rerun using `CORP\Administrator`.

```powershell
gpresult /scope computer /r
```

## Screenshot Capture Failure

The Print Screen button did not reliably capture screenshots inside the VMs. Screenshots were captured from the Windows host with VBoxManage:

```powershell
& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" controlvm "PC 01" screenshotpng "C:\Path\Screenshot.png"
```
