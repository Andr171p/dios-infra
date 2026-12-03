#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

ENVIRONMENT="${1:-internal}"

case "$ENVIRONMENT" in
  internal) ;;
  *)
    echo "Unsupported environment: $ENVIRONMENT" >&2
    echo "Usage: ./bootstrap.sh internal" >&2
    exit 1
    ;;
esac

INVENTORY="$ROOT/ansible/inventories/$ENVIRONMENT/hosts.yml"
VAULT_FILE="$ROOT/ansible/inventories/$ENVIRONMENT/group_vars/bootstrap.enc.yml"
VENV="$ROOT/.venv-bootstrap"
PLAYBOOK="$ROOT/ansible/playbooks/bootstrap.yml"

if [[ ! -f "$INVENTORY" ]]; then
  echo "Inventory not found: $INVENTORY" >&2
  exit 1
fi

if [[ ! -f "$VAULT_FILE" ]]; then
  echo "Missing vault file: $VAULT_FILE" >&2
  echo "Copy bootstrap.secrets.yml.example, fill secrets, encrypt to bootstrap.enc.yml" >&2
  echo "See bootstrap/README.md" >&2
  exit 1
fi

echo "==> Preparing DIOS Platform: $ENVIRONMENT"

bash "$ROOT/bootstrap/preflight.sh"

python3 -m venv "$VENV"
# shellcheck disable=SC1091
source "$VENV/bin/activate"
python -m pip install --upgrade pip
python -m pip install -r "$ROOT/bootstrap/requirements.txt"

export ANSIBLE_CONFIG="$ROOT/ansible/ansible.cfg"

ansible-galaxy collection install -r "$ROOT/bootstrap/requirements.yml"

# Forward extra ansible-playbook args, e.g.:
#   ./bootstrap.sh internal -e verification_require_media=false
ansible-playbook \
  -i "$INVENTORY" \
  "$PLAYBOOK" \
  --vault-id "${ENVIRONMENT}@prompt" \
  "${@:2}"

echo "==> Bootstrap completed for $ENVIRONMENT"
