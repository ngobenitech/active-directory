# Failure Scenario: GPO Not Applying

## Scenario

A configured GPO does not apply to a domain user or computer.

## Intentional Break

Remove `Authenticated Users` from GPO security filtering without adding the correct target security group.

## Symptoms

- Expected mapped drive does not appear.
- Desktop lockdown does not apply.
- `gpupdate /force` completes but settings remain unchanged.

## Investigation

```cmd
gpresult /h C:\Temp\gpresult.html
gpresult /r
rsop.msc
```

Check:

- GPO link enabled.
- GPO linked to correct OU.
- Security filtering includes the user/computer or group.
- Delegation includes read permissions.
- WMI filter is not excluding target.

## Root Cause

Security filtering prevented the user or computer from reading and applying the GPO.

## Resolution

1. Restore `Authenticated Users` read permission, or
2. Add correct security group to filtering and delegation.
3. Run:

```cmd
gpupdate /force
```

## Validation

- `gpresult /h` shows the GPO under Applied Group Policy Objects.
- Expected setting appears on the client.
