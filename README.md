# dios-infra

Platform repository for DIOS shared infrastructure: host bootstrap, GitOps, data stores, messaging, Temporal, ClamAV, and observability.

Products deploy from `dios-deployments` and consume resources through the [Infrastructure Contract](docs/INFRASTRUCTURE_CONTRACT.md).

## Quick map

| Path | Role |
| --- | --- |
| [`ansible/`](ansible/) | Ubuntu host → K3s |
| [`kubernetes/bootstrap/`](kubernetes/bootstrap/) | Install Argo CD once |
| [`kubernetes/clusters/`](kubernetes/clusters/) | App of Apps (what runs where) |
| [`kubernetes/platform|data|messaging|orchestration|security|observability/`](kubernetes/) | Component definitions |
| [`docs/`](docs/) | Architecture, contract, onboarding, DR, ADRs |
| [`recovery/`](recovery/) | Restore scripts and runbooks |

## Bootstrap (internal node)

```bash
# on srv-ai01, after cloning this repo and preparing Vault secrets
./bootstrap.sh internal
```

One playbook installs host foundation, K3s, Argo CD, Sealed Secrets trust,
GitHub/GHCR credentials, the root App of Apps, then verifies Applications
(including `stage-media` when sealed secrets decrypt).

- Secrets: [`bootstrap/README.md`](bootstrap/README.md)
- Wipe + first run: [`recovery/runbooks/internal-wipe.md`](recovery/runbooks/internal-wipe.md)
- Internal HTTPS trust: [`recovery/runbooks/internal-tls-trust.md`](recovery/runbooks/internal-tls-trust.md)
- Ansible details: [`ansible/README.md`](ansible/README.md)

Argo CD then reconciles platform → operators → data → temporal/clamav →
observability → `dios-deployments` (sync-wave 80).

Detailed design: [ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Technology choices

| Area | Choice |
| --- | --- |
| Host | Ansible + K3s |
| GitOps | Argo CD (App of Apps) |
| PostgreSQL | CloudNativePG |
| Temporal | Official Helm chart + external Postgres |
| ClamAV | Deployment + Service (Kustomize) |
| Metrics / logs / traces | kube-prometheus-stack, Loki, Alloy, Tempo |
| Secrets | Sealed Secrets |
| Ingress | Traefik (K3s) + cert-manager |
| Internal TLS | Private CA `ClusterIssuer/dios-internal-ca` ([trust runbook](recovery/runbooks/internal-tls-trust.md)) |

## Contributing

- Pin chart and image versions.
- Prefer upstream charts / operators over bespoke charts.
- One Argo CD Application per component.
- Stateful changes: review carefully; start with manual sync, not aggressive auto-prune.
- Meet the [Definition of Done](docs/INFRASTRUCTURE_CONTRACT.md#infrastructure-definition-of-done).
