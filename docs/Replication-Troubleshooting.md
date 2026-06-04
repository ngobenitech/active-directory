# Replication Troubleshooting

## Commands

```cmd
repadmin /showrepl
repadmin /replsummary
dcdiag /test:replications /v
```

## Common Symptoms

- GPO changes not appearing on clients.
- SYSVOL inconsistencies.
- Authentication failures against a specific DC.
- Event Viewer errors under Directory Service logs.

## Investigation Steps

1. Confirm DNS points to domain DNS servers.
2. Run `repadmin /replsummary`.
3. Run `dcdiag /v`.
4. Check Directory Service and DFS Replication event logs.
5. Confirm network connectivity between DCs.

## Evidence Required

- `repadmin /showrepl` output.
- `dcdiag` output.
- Event Viewer screenshot.
