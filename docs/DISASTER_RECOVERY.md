# Disaster recovery

On a single physical node, recoverability beats simulated HA. Every stateful component owns its backup strategy; a generic volume archive is not enough.

## Principles

- Component-specific backups live next to the component (e.g. `kubernetes/data/postgres/.../backup/`).
- Cross-cutting policies and verification live in `kubernetes/disaster-recovery/` and `recovery/`.
- Off-host object storage holds backup artifacts.
- Restore procedures are tested, not only documented.

## Component matrix

| Component | Mechanism | Notes |
| --- | --- | --- |
| PostgreSQL | CloudNativePG + Barman Cloud | Continuous WAL + scheduled base backups. PITR restores the whole cluster. |
| MongoDB | Logical dump / filesystem snapshot CronJob | Single-node RS; document restore path before relying on it. |
| Object storage | Provider versioning / replication | Bucket lifecycle owned with the storage overlay. |
| Redis | Optional RDB snapshots | Treat as cache unless explicitly promoted to durable store. |
| Temporal | Relies on PostgreSQL persistence | Restore Postgres first, then Temporal. |
| ClamAV | No signature-DB backup required | PVC speeds restart; signatures re-download from upstream. |
| etcd (K3s) | K3s etcd snapshots | Host-level; required for full cluster recovery. |

## Verification cadence

1. Weekly automated restore of a disposable PostgreSQL backup into a throwaway namespace/cluster.
2. Quarterly full runbook drill for host + etcd + platform data.
3. After major operator / chart upgrades, run the relevant restore test before enabling auto-sync prune.

## Runbooks

- [PostgreSQL restore](../recovery/runbooks/postgres-restore.md)
- [Cluster bootstrap recovery](../recovery/runbooks/cluster-bootstrap.md)
