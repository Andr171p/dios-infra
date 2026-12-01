# Cross-cutting DR policies

Component-specific backup CRs live next to each stateful component. This directory holds cluster-wide expectations:

- Off-host retention ≥ 14 days for PostgreSQL base backups + WAL
- Weekly automated restore verification Job (see `verification/`)
- etcd snapshots retained on the host under `/var/lib/dios/etcd-snapshots` (K3s default + Ansible data dir)
