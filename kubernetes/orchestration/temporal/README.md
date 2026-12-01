# Temporal

One Temporal server for the internal cluster. Workers stay in product repositories.

```text
temporal-frontend.platform-workflows.svc.cluster.local:7233
```

Chart: official `temporal` **1.8.0** from `https://go.temporal.io/helm-charts`.

Namespaces: `{environment}-{service}` (for example `stage-media`). Task queues stay short workload names (`ingestion`).

## Secrets

Create DB password secrets in `platform-workflows` before syncing Temporal:

```bash
kubectl -n platform-workflows create secret generic temporal-db \
  --from-literal=password='...'
kubectl -n platform-workflows create secret generic temporal-visibility-db \
  --from-literal=password='...'
```

Passwords must match the CNPG roles `temporal` / `temporal_visibility`. Schema jobs run only after those databases exist and are Ready.
