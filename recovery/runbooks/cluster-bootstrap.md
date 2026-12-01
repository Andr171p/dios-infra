# Runbook · cluster bootstrap recovery

1. Rebuild Ubuntu host (or restore disk).
2. Run `ansible-playbook playbooks/site.yml` with the known `node_ip`.
3. Restore K3s etcd snapshot if recovering an existing cluster identity is required; otherwise continue as new cluster.
4. Run `ansible-playbook playbooks/bootstrap-gitops.yml`.
5. Recreate sealed / generated secrets (`ensure-postgres-role-secrets.sh`, Mongo root, Temporal DB secrets).
6. Sync Argo Applications in wave order; for stateful apps use manual sync.
7. Restore PostgreSQL from off-host backup before starting Temporal / products.
8. Verify contracts ConfigMaps in `dios-stage` / `dios-demo`.
