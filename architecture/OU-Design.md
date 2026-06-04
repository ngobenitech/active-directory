# OU Design

## OU Structure

```text
corp.local
└── Corp
    ├── Users
    │   ├── IT
    │   ├── HR
    │   ├── Finance
    │   └── Operations
    ├── Computers
    ├── Servers
    ├── Groups
    ├── Service Accounts
    └── Disabled Users
```

## Design Reasoning

- `Users` is separated by department to support targeted policies and reporting.
- `Computers` is separated from `Servers` to avoid applying workstation policies to servers.
- `Groups` centralizes role-based security groups.
- `Service Accounts` separates non-human identities for audit and access review.
- `Disabled Users` stores disabled accounts for retention before deletion.

## Controls

- Accidental deletion protection enabled on OUs.
- Delegation should be applied to groups, not individuals.
- Disabled users should be moved out of active department OUs.
