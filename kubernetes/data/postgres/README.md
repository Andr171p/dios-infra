# PostgreSQL · CloudNativePG

Shared instance `postgres-shared` in `platform-data`.

Pinned image: `ghcr.io/cloudnative-pg/postgresql:17.12-standard-trixie` (PostgreSQL 17). Requires `ghcr.io` from the node. Bare tags like `:17.12` do **not** exist.

If the Cluster stays in `Setting up primary` with PVC `status=initializing`, follow [bootstrap-triage](../../../recovery/runbooks/bootstrap-triage.md) (delete Cluster + PVC, re-sync).

Endpoint for applications:

```text
postgres-shared-rw.platform-data.svc.cluster.local:5432
```

## Layout

| Path | Purpose |
| --- | --- |
| `operator/` | Helm values for CloudNativePG operator |
| `base/` | Base Cluster CR |
| `overlays/internal/` | Internal size, roles, databases, backup schedule |

## Before first sync

Role password Secrets must exist in `platform-data` (names `role-*` referenced from `cluster-patch.yaml`). Generate them with:

```bash
bash recovery/scripts/ensure-postgres-role-secrets.sh
```

Do not commit plaintext passwords. Prefer sealing the generated Secrets with `kubeseal` once the controller is up.

## Isolation

Each product/environment gets its own database and roles. Applications must not CONNECT to foreign databases. Schema migrations stay in product repos; `dios-infra` only provisions DB + roles.
