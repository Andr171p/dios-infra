#!/usr/bin/env bash
# Create mongodb-root / mongodb-keyfile in platform-data if missing.
set -euo pipefail
kubectl=${KUBECTL:-kubectl}
ns=platform-data

if ! $kubectl get ns "$ns" >/dev/null 2>&1; then
  $kubectl create namespace "$ns"
fi

if $kubectl -n "$ns" get secret mongodb-root >/dev/null 2>&1; then
  echo "keep mongodb-root"
else
  $kubectl -n "$ns" create secret generic mongodb-root \
    --from-literal=username=root \
    --from-literal=password="$(openssl rand -hex 24)"
  echo "created mongodb-root"
fi

if $kubectl -n "$ns" get secret mongodb-keyfile >/dev/null 2>&1; then
  echo "keep mongodb-keyfile"
else
  $kubectl -n "$ns" create secret generic mongodb-keyfile \
    --from-literal=keyfile="$(openssl rand -base64 756)"
  echo "created mongodb-keyfile"
fi
