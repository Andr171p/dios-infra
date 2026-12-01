# Recovery verification

Add CronJobs / Argo Workflows here that:

1. Restore the latest PostgreSQL backup into a disposable namespace
2. Assert row-level fixtures
3. Tear down within TTL

Scripts used by those Jobs live in `recovery/scripts/`.
