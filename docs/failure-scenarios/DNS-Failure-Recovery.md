# Failure Scenario: DNS Failure Recovery

## Scenario

A domain-joined client cannot authenticate reliably and Group Policy does not apply.

## Intentional Break

Set the Windows client DNS server to an incorrect public DNS server such as `8.8.8.8` instead of the domain controller IP `192.168.10.10`.

## Symptoms

- Domain login delay or failure.
- `gpupdate /force` fails.
- `nslookup corp.local` does not return the domain controller.
- Client cannot locate a domain controller.

## Investigation

```cmd
ipconfig /all
nslookup corp.local
nltest /dsgetdc:corp.local
gpupdate /force
```

## Root Cause

The client was using a non-domain DNS resolver. Active Directory requires domain clients to use AD-integrated DNS so they can locate SRV records for domain controllers.

## Resolution

1. Set client DNS to `192.168.10.10`.
2. Flush DNS cache:

```cmd
ipconfig /flushdns
```

3. Re-register DNS:

```cmd
ipconfig /registerdns
```

4. Force Group Policy update:

```cmd
gpupdate /force
```

## Validation

```cmd
nslookup corp.local
nltest /dsgetdc:corp.local
gpresult /r
```

## Evidence To Capture

- Broken `ipconfig /all` output.
- Failed `nslookup` output.
- Corrected DNS settings.
- Successful `nltest` output.
- Successful `gpupdate /force` output.
