# PostgreSQL · CloudNativePG

Shared instance `postgres-shared` in `platform-data`.

Pinned image: `ghcr.io/cloudnative-pg/postgresql:18.7-standard-trixie` (PostgreSQL **18**).
Requires `ghcr.io` from the node. Bare tags like `:18.7` do **not** exist.

PostgreSQL 18 is required by Media (`uuidv7()` / `uuid_generate_v7()` in Alembic).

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
| `overlays/internal/` | Internal size, roles, databases, backup schedule, product grants |

## Before first sync

Role password Secrets must exist in `platform-data` (names `role-*` referenced from `cluster-patch.yaml`). Generate them with:

```bash
bash recovery/scripts/ensure-postgres-role-secrets.sh
```

Do not commit plaintext passwords. Prefer sealing the generated Secrets with `kubeseal` once the controller is up.

## Isolation

Each product/environment gets its own database and roles. Applications must not CONNECT to foreign databases. Schema migrations stay in product repos; `dios-infra` only provisions DB + roles.

Bootstrap runs `REVOKE ALL ON SCHEMA public FROM PUBLIC`. Product grants are applied by the PostSync Job `postgres-product-grants` (owner → migrator/app).

## Major upgrade 17 → 18 (internal training cluster)

Prefer a **wipe + `./bootstrap.sh internal`** on the training node (see
[`recovery/runbooks/internal-wipe.md`](../../../recovery/runbooks/internal-wipe.md)).
In-place `pg_upgrade` is possible but leaves partial manual state that fights GitOps.

`postgres-shared` Application uses automated sync. Changing `imageName` to PostgreSQL 18
on an existing single-instance Cluster triggers CNPG **offline in-place** `pg_upgrade`.

```bash
kubectl -n platform-data get cluster postgres-shared -o yaml | sed -n '/status:/,$p'
kubectl -n platform-data get jobs,pods
kubectl -n platform-data logs -l job-name --tail=100
```

After Cluster is Healthy on major 18, confirm PostSync Job `postgres-product-grants`
succeeds, then re-sync `stage-media`.

Same Debian lineage is required (`*-standard-trixie` → `*-standard-trixie`). Do not jump OS distro in the same upgrade.
