# Runbook · bootstrap triage (single-node)

Use when Argo is up but stateful apps stay Progressing / CrashLoop.

## 0. Quick health

```bash
K="sudo /usr/local/lib/dios/bin/kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml"
$K get nodes
$K top nodes
$K get applications -n argocd -o wide
$K get pods -A | grep -vE 'Running|Completed'
```

## 1. Postgres stuck in "Setting up primary" / PVC initializing

Usually a failed `initdb` Job left the PVC annotated as initializing.

```bash
$K delete cluster postgres-shared -n platform-data --wait=true
$K delete pvc postgres-shared-1 -n platform-data --wait=true
# Confirm secrets exist:
$K get secrets -n platform-data | grep '^role-'
# Re-sync (Application has no auto-sync by default):
$K patch application postgres-shared -n argocd --type merge \
  -p '{"metadata":{"annotations":{"argocd.argoproj.io/refresh":"hard"}}}'
# Or: argocd app sync postgres-shared --core  (context namespace=argocd)
```

Requires **ghcr.io** reachable for `ghcr.io/cloudnative-pg/postgresql:18.7-standard-trixie`
(pull secret `ghcr-readonly` is created by `./bootstrap.sh internal`).

Prefer wipe + bootstrap on the training node over repeated manual PVC deletes:
[`internal-wipe.md`](internal-wipe.md).

```bash
curl -sI --max-time 20 https://ghcr.io/v2/ | head -n1
```

## 2. MongoDB rs-init: "Password contains unescaped characters"

Fixed in git (use `mongosh -u/-p`, never raw URL). After pull/sync:

```bash
$K delete job -n platform-data -l app.kubernetes.io/name=mongodb --wait=false
$K annotate application mongodb-shared -n argocd argocd.argoproj.io/refresh=hard --overwrite
# Ensure secrets:
$K get secret mongodb-root mongodb-keyfile -n platform-data
```

## 3. ClamAV CDN cool-down

Logs show `error code 429 or 403` / `cool-down until after: …`. Wait until that UTC time, keep **demo replicas at 0**, only Stage downloading. Then:

```bash
$K delete pod -n platform-security-stage -l app.kubernetes.io/name=clamav
```

## 4. Resource pressure

If `top nodes` shows memory >75%, do not sync Temporal until Postgres is Healthy. Observability + two ClamAV + CNPG will OOM on a small box.

## 5. Temporal (after Postgres Healthy)

```bash
# passwords must match CNPG roles temporal / temporal_visibility
$K -n platform-workflows create secret generic temporal-db \
  --from-literal=password="$( $K -n platform-data get secret role-temporal -o jsonpath='{.data.password}' | base64 -d )"
$K -n platform-workflows create secret generic temporal-visibility-db \
  --from-literal=password="$( $K -n platform-data get secret role-temporal-visibility -o jsonpath='{.data.password}' | base64 -d )"
$K patch application temporal -n argocd --type merge \
  -p '{"spec":{"syncPolicy":{"automated":{"prune":false}}}}'
```
