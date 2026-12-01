# Ansible · host foundation

## Internal node

```bash
cd ansible
# edit inventories/internal/hosts.yml → ansible_host / node_ip
ansible-playbook -i inventories/internal/hosts.yml playbooks/site.yml
ansible-playbook -i inventories/internal/hosts.yml playbooks/bootstrap-gitops.yml
```

`site.yml` installs base packages, hardening, data dirs, and K3s.
`bootstrap-gitops.yml` installs Argo CD + Sealed Secrets once, then applies the root App of Apps.

After that, do not manage platform workloads with Ansible — Argo CD owns them.
