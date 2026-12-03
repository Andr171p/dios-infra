# Runbook · wipe + first bootstrap (internal training)

Use only on the **training** node (`srv-ai01` / inventory `dios-internal`).  
This destroys K3s state, PVCs, and Argo CD Applications. Production clusters must not use these steps.

## Preconditions

1. Vault password stored in your password manager (not in git).
2. Encrypted secrets file present on the node (or created before bootstrap):

```bash
cp ansible/inventories/internal/group_vars/bootstrap.secrets.yml.example /tmp/bootstrap.secrets.yml
# fill github.token (or App), ghcr.*, object_storage.*
ansible-vault encrypt --vault-id internal@prompt \
  --output ansible/inventories/internal/group_vars/bootstrap.enc.yml \
  /tmp/bootstrap.secrets.yml
shred -u /tmp/bootstrap.secrets.yml
```

3. Prefer keeping a Sealed Secrets recovery bundle so existing `dios-deployments` SealedSecrets keep working:

```bash
sudo mkdir -p /var/lib/dios/backups/sealed-secrets
# If the cluster is still up:
sudo /usr/local/lib/dios/bin/kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml \
  -n kube-system get secrets -l sealedsecrets.bitnami.com/sealed-secrets-key=active \
  -o yaml | sudo tee /var/lib/dios/backups/sealed-secrets/pre-wipe.yaml >/dev/null
```

Copy that directory off-box before wipe if you care about decrypting current Git secrets.

4. Confirm repo URLs are `Andr171p/dios-infra` and `Andr171p/dios-deployments` (see `group_vars/all.yml`).

## Wipe (destructive)

```bash
cd /path/to/dios-infra
sudo ./recovery/scripts/wipe-internal-k3s.sh
```

The script stops K3s, removes `/var/lib/rancher/k3s`, `/etc/rancher/k3s`, and local-path PVC data under `/var/lib/dios/local-path`, then leaves OS packages and `/var/lib/dios/backups` intact.

Manual equivalent:

```bash
sudo systemctl stop k3s || true
sudo /usr/local/bin/k3s-uninstall.sh || true
sudo rm -rf /var/lib/rancher/k3s /etc/rancher/k3s /var/lib/dios/local-path
# Keep: /var/lib/dios/backups/sealed-secrets
```

## First bootstrap

```bash
git pull --ff-only   # ensure PG 18.7 + grants + bootstrap roles are on main
./bootstrap.sh internal
# vault password prompt
```

Idempotent re-run on a live stand is verify-oriented: roles skip K3s/Argo reinstall when already present and do not rotate sealing keys.

### If Media SealedSecrets do not match cluster keys

1. Bootstrap infra only:

```bash
./bootstrap.sh internal -e verification_require_media=false
# or after a failed Media verify:
make verify ENVIRONMENT=internal   # will fail until sealed
```

`bootstrap.sh` does not forward `-e` today — use:

```bash
. .venv-bootstrap/bin/activate
export ANSIBLE_CONFIG=ansible/ansible.cfg
ansible-playbook -i ansible/inventories/internal/hosts.yml \
  ansible/playbooks/bootstrap.yml \
  --vault-id internal@prompt \
  -e verification_require_media=false
```

2. Export sealing cert and seal Media secrets (from a machine with `dios-deployments`):

```bash
K="sudo /usr/local/lib/dios/bin/kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml"
$K -n kube-system get secret \
  -l sealedsecrets.bitnami.com/sealed-secrets-key=active \
  -o jsonpath='{.items[0].data.tls\.crt}' | base64 -d > certificates/internal.pem
# fill plaintext env, then:
uv run python scripts/seal.py --env stage --service media --cert certificates/internal.pem
git add environments/stage/media/secrets.yaml
git commit -m "seal(stage/media): cluster keys after internal wipe"
git push
```

3. Full verify (must pass):

```bash
make verify
```

Expected: Applications Healthy including `stage-media`; `media-migrate` Completed; `media-api` / `media-worker` / `media-outbox` Ready.

## Enable Media promote CI

In `dio.media.srv` `.github/workflows/ci.yml`, uncomment the `promote` job and pin:

```yaml
uses: Andr171p/dios-ci/.github/workflows/promote-artifact.yml@f1423d6fbfd28f0d7336c61efc930690afb8d2a8
```

Add repository secret `DEPLOYMENT_TOKEN` (PAT/fine-grained token that can open PRs on `dios-deployments` and dispatch as required by `promote-stage.yml`).

Daily path after that: merge Media `main` → `dios-ci` publish → `artifact-published` → release.yaml PR → Argo. No routine `kubectl` / GRANT / uuid polyfill.

## Rollback of the wipe itself

There is no in-place undo. Restore from etcd/PVC backups only if you took them; otherwise re-bootstrap from Git + Vault as above.
