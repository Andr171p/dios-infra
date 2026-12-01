# Runbook · PostgreSQL restore

## Scope

Restore `postgres-shared` from Barman / CNPG backup into a recovery cluster, then extract a single database if needed.

## Preconditions

- Object-store credentials available
- Spare disk for a temporary cluster PVC
- Application writes paused or accepted data loss window understood

## Steps

1. Scale down writers that depend on the target database (`dios-deployments`).
2. Create a recovery CNPG `Cluster` with `spec.bootstrap.recovery` pointing at the backup.
3. Wait until the recovery cluster is Healthy.
4. Dump the required database (`pg_dump`) and restore into a new primary, **or** promote the recovery cluster after validation.
5. Re-project credentials / update Services if the primary identity changed.
6. Run product smoke tests.
7. Delete temporary recovery resources.

PITR restores the whole PostgreSQL instance. For a single DB, restore aside and extract.
