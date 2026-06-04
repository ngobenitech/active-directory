# Network Topology

## Logical Design

```text
Internet / Host Network
        |
Lab NAT / Internal Switch
        |
192.168.10.0/24
        |
+--------------------------+
| DC01                     |
| Windows Server           |
| IP: 192.168.10.10        |
| Roles: AD DS, DNS, DHCP  |
+--------------------------+
        |
+--------------------------+
| WIN11-CLIENT01           |
| Windows 11 Enterprise    |
| DHCP Client              |
| Domain Joined            |
+--------------------------+
```

## Domain

- Domain name: `corp.local`
- NetBIOS name: `CORP`
- Domain controller: `DC01`
- DNS server: `192.168.10.10`
- DHCP range: `192.168.10.100 - 192.168.10.200`

## Validation Evidence Required

- `ipconfig /all` from DC01 and client.
- DNS forward lookup zone screenshot.
- Domain join success screenshot.
- `nltest /dsgetdc:corp.local` output.
- `dcdiag /v` output.
