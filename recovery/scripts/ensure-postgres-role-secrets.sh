#!/usr/bin/env bash
# Create missing CNPG role password Secrets in platform-data.
# Safe to re-run: existing secrets are left untouched.
set -euo pipefail
kubectl=${KUBECTL:-kubectl}
ns=platform-data
# secret_name:pg_role_name
roles=(
  role-stage-media-owner:stage_media_owner
  role-stage-media-app:stage_media_app
  role-stage-media-migrator:stage_media_migrator
  role-demo-media-owner:demo_media_owner
  role-demo-media-app:demo_media_app
  role-demo-media-migrator:demo_media_migrator
  role-stage-kb-owner:stage_kb_owner
  role-stage-kb-app:stage_kb_app
  role-demo-kb-owner:demo_kb_owner
  role-demo-kb-app:demo_kb_app
  role-stage-iam-owner:stage_iam_owner
  role-stage-iam-app:stage_iam_app
  role-demo-iam-owner:demo_iam_owner
  role-demo-iam-app:demo_iam_app
  role-stage-messenger-owner:stage_messenger_owner
  role-stage-messenger-app:stage_messenger_app
  role-demo-messenger-owner:demo_messenger_owner
  role-demo-messenger-app:demo_messenger_app
  role-temporal:temporal
  role-temporal-visibility:temporal_visibility
)

if ! $kubectl get ns "$ns" >/dev/null 2>&1; then
  $kubectl create namespace "$ns"
fi
for entry in "${roles[@]}"; do
  name=${entry%%:*}
  username=${entry##*:}
  if $kubectl -n "$ns" get secret "$name" >/dev/null 2>&1; then
    echo "keep $name"
    continue
  fi
  password=$(openssl rand -base64 32 | tr -d '\n')
  $kubectl -n "$ns" create secret generic "$name" \
    --from-literal=username="$username" \
    --from-literal=password="$password"
  echo "created $name"
done
