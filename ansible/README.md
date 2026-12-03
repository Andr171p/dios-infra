# Ansible · host foundation + one-command bootstrap

## One command (preferred)

From the repo root on the node:

```bash
./bootstrap.sh internal
```

This runs preflight, installs pinned Ansible into `.venv-bootstrap`, then
`ansible/playbooks/bootstrap.yml`:

base → hardening → storage → k3s → argocd → bootstrap_credentials →
sealed_secrets_keys → gitops → verification.

Secrets come from Vault file
`inventories/internal/group_vars/bootstrap.enc.yml`
(see `group_vars/bootstrap.secrets.yml.example` and [`../bootstrap/README.md`](../bootstrap/README.md)).

```bash
make status    # Application SYNC/HEALTH snapshot
make verify    # fail if infra / stage-media not Healthy
make wipe-help # print wipe runbook head
```

## Legacy split playbooks

```bash
cd ansible
ansible-playbook -i inventories/internal/hosts.yml playbooks/site.yml
ansible-playbook -i inventories/internal/hosts.yml playbooks/bootstrap-gitops.yml
```

Prefer `bootstrap.yml` for new stands. `bootstrap-gitops.yml` remains for
incremental recovery of Argo only.

### Registry access

On the internal node `docker.io` and `quay.io` work; `public.ecr.aws` (CloudFront)
does not. Inventory therefore only rewrites ECR library paths to Docker Hub.
Details: [`docs/REGISTRY_ACCESS.md`](../docs/REGISTRY_ACCESS.md).

After bootstrap, do not manage platform workloads with Ansible — Argo CD owns them.

## Wipe (training only)

See [`../recovery/runbooks/internal-wipe.md`](../recovery/runbooks/internal-wipe.md).
