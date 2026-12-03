# DIOS Platform bootstrap

Entry point: [`../bootstrap.sh`](../bootstrap.sh)

```bash
./bootstrap.sh internal
```

Prompts for the Ansible Vault password that decrypts
`ansible/inventories/internal/group_vars/bootstrap.enc.yml`.

## Prepare secrets once

```bash
cp ansible/inventories/internal/group_vars/bootstrap.secrets.yml.example \
   /tmp/bootstrap.secrets.yml
# edit /tmp/bootstrap.secrets.yml
ansible-vault encrypt --vault-id internal@prompt \
  --output ansible/inventories/internal/group_vars/bootstrap.enc.yml \
  /tmp/bootstrap.secrets.yml
shred -u /tmp/bootstrap.secrets.yml
```

Do not commit plaintext secrets. Commit only `bootstrap.enc.yml`.

## What Ansible owns vs Argo CD

| Ansible | Argo CD |
| --- | --- |
| OS, disks, K3s, Argo install | Namespaces, operators, data plane |
| Bootstrap Git/GHCR credentials | Workloads, ApplicationSets |
| Sealed Secrets key import/backup | Application secrets in Git |
| Root Application apply + verify | Continuous reconciliation |

## Wipe / reinstall

Training cluster only: [`../recovery/runbooks/internal-wipe.md`](../recovery/runbooks/internal-wipe.md).
