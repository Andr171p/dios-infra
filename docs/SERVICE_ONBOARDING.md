# Service onboarding

How a product starts using platform resources without owning their lifecycle.

## Steps

1. **Infrastructure request** — list required dependencies (Postgres, Temporal, Redis, S3, ClamAV, …).
2. **PR in `dios-infra`** — add databases/roles, Temporal namespaces, buckets, vhosts/topics, NetworkPolicy allowances, and application ConfigMap/Secret projections.
3. **Reconciliation** — Argo CD + operators create the resources; verify readiness.
4. **Connection configuration** — ConfigMap + Secret appear in the product namespace (`dios-stage` / `dios-demo`).
5. **PR in `dios-deployments`** — wire API, workers, migration Job to those references.
6. **Continuous delivery** — later product releases should not need `dios-infra` changes unless new resources are required.

## PostgreSQL checklist

- [ ] Database CR for the environment
- [ ] Owner / migrator / app roles (or app + migrator on day one)
- [ ] `REVOKE CONNECT ON DATABASE … FROM PUBLIC` (or equivalent) and no grants on other DBs
- [ ] Credentials projected into the product namespace
- [ ] Backup coverage confirmed for the shared cluster

## Temporal checklist

- [ ] Namespace `{env}-{service}` created by provisioning Job
- [ ] Retention policy set
- [ ] Workers remain in the product repository / deployment
- [ ] Config exposes server address + namespace + task queues

## ClamAV checklist (Media)

- [ ] Scanner overlay for the environment
- [ ] NetworkPolicy allows only trusted ingestion workers
- [ ] Host/port delivered via infrastructure ConfigMap
- [ ] Scan size limits aligned with Media policy

## After onboarding

Product teams own application health, migrations, and worker scaling. Platform teams own operator upgrades, capacity, backups, and shared-service SLOs.
