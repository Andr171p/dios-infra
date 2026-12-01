# MongoDB

Single-node replica set `mongodb-shared` for internal environments. Useful for transactions / change streams; not HA.

Create root credentials before sync:

```bash
kubectl -n platform-data create secret generic mongodb-root \
  --from-literal=username=root \
  --from-literal=password="$(openssl rand -base64 24)"
```

Per-product databases and users are added as overlays when AI Chats (or others) onboard.
