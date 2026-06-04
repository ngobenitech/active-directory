# Security Baseline GPO

## Workstation Controls

- Enable Windows Defender real-time protection.
- Enable Windows Firewall.
- Disable anonymous SID enumeration.
- Disable LM and NTLMv1 where possible.
- Enable SMB signing where supported.
- Enable PowerShell script block logging.
- Disable guest account.
- Rename local administrator account.

## Validation

Use `gpresult /h`, Event Viewer, and Local Security Policy on the client to confirm settings.
