#!/usr/bin/env bash
# Wait until the latest media-migrate Job reports succeeded=1.
set -euo pipefail

KUBECTL="${KUBECTL:?}"
KUBECONFIG="${KUBECONFIG:?}"
NS="${MEDIA_NAMESPACE:-dios-stage}"
TIMEOUT="${TIMEOUT_SECONDS:-1800}"
POLL="${POLL_SECONDS:-20}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

kc() {
  # shellcheck disable=SC2086
  $KUBECTL --kubeconfig="$KUBECONFIG" "$@"
}

deadline=$((SECONDS + TIMEOUT))
while true; do
  line="$(kc -n "$NS" get jobs -o json 2>/dev/null | python3 "$SCRIPT_DIR/latest-migrate-status.py")"
  echo "$(date -u +%H:%M:%S) migrate: $line"
  if [[ "$line" == *succeeded=1* ]]; then
    exit 0
  fi
  if echo "$line" | grep -Eq 'failed=[1-9]'; then
    echo "migrate job failed: $line" >&2
    exit 1
  fi
  if ((SECONDS >= deadline)); then
    echo "timeout waiting for Media migrate Completed" >&2
    exit 1
  fi
  sleep "$POLL"
done
