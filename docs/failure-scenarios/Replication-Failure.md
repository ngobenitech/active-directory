# Failure Scenario: Replication Failure

## Scenario

In a multi-domain-controller lab, changes made on one DC do not appear on another DC.

## Symptoms

- Newly created user missing on secondary DC.
- GPO updates inconsistent.
- Directory Service event log shows replication errors.

## Investigation

```cmd
repadmin /replsummary
repadmin /showrepl
dcdiag /test:replications /v
```

## Common Root Causes

- DNS misconfiguration.
- Network connectivity issue between DCs.
- Time synchronization problem.
- Firewall blocking replication ports.
- Lingering objects or stale metadata.

## Resolution

1. Fix DNS first.
2. Confirm both DCs can resolve each other.
3. Confirm time sync.
4. Force replication:

```cmd
repadmin /syncall /AdeP
```

5. Re-run replication checks.

## Validation

- `repadmin /replsummary` shows no failures.
- Newly created AD object appears on both DCs.
- Event logs show successful replication.
