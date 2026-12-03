#!/usr/bin/env bash
# DESTRUCTIVE: wipe K3s + local-path data on the internal training node.
# Keeps OS packages and /var/lib/dios/backups (sealed-secrets recovery).
set -euo pipefail

if [[ "${DIOS_CONFIRM_WIPE:-}" != "internal" ]]; then
  echo "Refusing wipe. Re-run with: DIOS_CONFIRM_WIPE=internal $0" >&2
  exit 2
fi

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Run as root (sudo)." >&2
  exit 1
fi

echo "==> Stopping k3s"
systemctl stop k3s 2>/dev/null || true

if [[ -x /usr/local/bin/k3s-uninstall.sh ]]; then
  echo "==> k3s-uninstall.sh"
  /usr/local/bin/k3s-uninstall.sh || true
fi

echo "==> Removing K3s state and local-path volumes"
rm -rf /var/lib/rancher/k3s /etc/rancher/k3s /var/lib/dios/local-path

echo "==> Preserved backups (if any): /var/lib/dios/backups"
ls -la /var/lib/dios/backups 2>/dev/null || true

echo "==> Wipe complete. Next: ./bootstrap.sh internal"
