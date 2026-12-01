# Ansible · host foundation

## Internal node

```bash
cd ansible
# edit inventories/internal/hosts.yml → ansible_host / node_ip
ansible-playbook -i inventories/internal/hosts.yml playbooks/site.yml
ansible-playbook -i inventories/internal/hosts.yml playbooks/bootstrap-gitops.yml
```

`site.yml` installs base packages, hardening, data dirs, and K3s (including `registries.yaml`).
`bootstrap-gitops.yml` installs Argo CD + Sealed Secrets once, then applies the root App of Apps.

### Registry access

On the internal node `docker.io` and `quay.io` work; `public.ecr.aws` (CloudFront) does not. Inventory therefore only rewrites ECR library paths to Docker Hub. Details: [`docs/REGISTRY_ACCESS.md`](../docs/REGISTRY_ACCESS.md).

```bash
ansible-playbook -i inventories/internal/hosts.yml playbooks/site.yml            # registries.yaml + K3s restart
ansible-playbook -i inventories/internal/hosts.yml playbooks/bootstrap-gitops.yml # Argo redis → docker.io via kustomize
```

After that, do not manage platform workloads with Ansible — Argo CD owns them.
