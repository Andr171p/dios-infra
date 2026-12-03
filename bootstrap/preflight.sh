#!/usr/bin/env bash
# Minimal host prerequisites for DIOS bootstrap (idempotent).
set -euo pipefail

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "missing required command: $1" >&2
    return 1
  fi
}

echo "==> preflight: checking base tools"

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required" >&2
  exit 1
fi

PYTHON_VERSION="$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')"
python3 -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)' || {
  echo "python3 >= 3.11 required (found ${PYTHON_VERSION})" >&2
  exit 1
}

need_cmd curl
need_cmd tar
need_cmd gzip
need_cmd openssl

if ! python3 -c 'import venv' >/dev/null 2>&1; then
  echo "python3 venv module is required (install python3-venv)" >&2
  exit 1
fi

if [[ "$(id -u)" -eq 0 ]]; then
  echo "warning: running as root; prefer a sudo-capable user" >&2
fi

echo "==> preflight: ok (python ${PYTHON_VERSION})"
