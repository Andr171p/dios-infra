# MongoDB

Single-node replica set `mongodb-shared` for internal environments. Useful for transactions / change streams; not HA.

Create root credentials before sync (prefer hex — avoids URI-special chars in tooling):

```bash
kubectl -n platform-data create secret generic mongodb-root \
  --from-literal=username=root \
  --from-literal=password="$(openssl rand -hex 24)"

kubectl -n platform-data create secret generic mongodb-keyfile \
  --from-literal=keyfile="$(openssl rand -base64 756)"
```

The PostSync `mongodb-rs-init` Job URL-encodes the password for `mongosh`. If the Job is stuck failing, delete it and re-sync: hooks use `BeforeHookCreation`.

Per-product databases and users are added as overlays when AI Chats (or others) onboard.
