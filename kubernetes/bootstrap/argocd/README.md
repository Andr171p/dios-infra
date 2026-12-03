# Argo CD bootstrap

Installed once by Ansible (`playbooks/bootstrap.yml` role `argocd`, or legacy
`playbooks/bootstrap-gitops.yml`) from the pinned upstream `install.yaml`.

Pinned version: **Argo CD v3.6.3**.

## Redis image

Upstream references `public.ecr.aws/docker/library/redis:8.10.1-alpine`. On the internal node that registry’s CloudFront CDN times out; `docker.io` and `quay.io` work.

Bootstrap therefore applies install.yaml through kustomize with:

```yaml
images:
  - name: public.ecr.aws/docker/library/redis
    newName: docker.io/library/redis
    newTag: "8.10.1-alpine"
```

Host-level `/etc/rancher/k3s/registries.yaml` still rewrites any remaining `public.ecr.aws/docker/library/*` pulls. Prefer this pair over strategic-merge patches on `Deployment/argocd-redis`.

See [REGISTRY_ACCESS.md](../../../docs/REGISTRY_ACCESS.md).

This directory only holds helpers after the upstream install. The root App of Apps is `kubernetes/clusters/internal/root-application.yaml`.
