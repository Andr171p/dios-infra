# Postgres role secrets

Do not commit plaintext passwords.

Generate missing Secrets on the cluster:

```bash
bash recovery/scripts/ensure-postgres-role-secrets.sh
```

Optionally seal them with `kubeseal` and commit SealedSecret manifests here later.
