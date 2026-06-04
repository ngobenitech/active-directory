# USB Restriction GPO

## Objective

Reduce data exfiltration risk by limiting removable storage usage.

## Suggested Policy Path

```text
Computer Configuration > Administrative Templates > System > Removable Storage Access
```

## Lab Setting

- Deny write access to removable disks.
- Allow keyboard and mouse devices.
- Document exceptions for approved business devices.

## Validation

1. Insert test USB storage device.
2. Attempt file write.
3. Confirm write is blocked.
4. Capture screenshot of policy and client result.
