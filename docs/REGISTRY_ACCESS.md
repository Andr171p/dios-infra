# Registry access · internal node

Verified from the internal DIOS host:

| Registry | Reachable | Notes |
| --- | --- | --- |
| `docker.io` / `registry-1.docker.io` | yes | Anonymous `GET /v2/` → 401 is expected and means TLS+HTTP work |
| `quay.io` | yes | Argo CD controller images pull successfully |
| `public.ecr.aws` (CloudFront blob CDN) | **no** | Timeouts; Argo CD redis upstream image fails here |

| `ghcr.io` | required for CNPG | `curl -sI --max-time 20 https://ghcr.io/v2/` — must not hang; needed for Postgres images |
| `registry.k8s.io` | measure when needed | Traefik/coredns usually already cached by K3s |

## Policy

1. **Do not** patch individual Deployments for every blocked registry.
2. **Host:** `/etc/rancher/k3s/registries.yaml` rewrites unreachable registries to a working endpoint (`dios_registry_mirrors` in Ansible inventory).
3. **Bootstrap:** Argo CD `install.yaml` additionally rewrites redis via kustomize `images:` so desired state does not name `public.ecr.aws`.
4. Prefer fully-qualified image names in platform manifests (`docker.io/library/...`, `ghcr.io/...`, `quay.io/...`) so pull behavior is explicit.

## Current rewrite

`public.ecr.aws/docker/library/<name>` → `registry-1.docker.io/library/<name>`

Configured in `ansible/inventories/internal/group_vars/all.yml`.
