# Failure Scenario: Domain Join Failure

## Scenario

A Windows client fails to join `corp.local`.

## Symptoms

- Error: domain could not be contacted.
- DNS lookup for domain fails.
- Client cannot locate SRV records.

## Investigation Commands

```cmd
ipconfig /all
ping 192.168.10.10
nslookup corp.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.corp.local
nltest /dsgetdc:corp.local
```

## Possible Root Causes

- Client DNS points to router or public DNS.
- DC firewall blocks required ports.
- Client and DC are on different isolated networks.
- Time skew is greater than Kerberos tolerance.
- Duplicate computer object exists.

## Resolution Steps

1. Set DNS to domain controller IP.
2. Confirm network connectivity to DC.
3. Confirm time sync:

```cmd
w32tm /query /status
```

4. Remove stale computer object if required.
5. Retry domain join.

## Validation

- Client appears under ADUC Computers container or target workstation OU.
- System Properties shows domain `corp.local`.
- Domain user can sign in.
