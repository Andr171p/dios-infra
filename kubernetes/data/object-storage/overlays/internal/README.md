# Object storage (internal)

Prefer an external S3-compatible endpoint when available. For a fully local bootstrap, add a MinIO / RustFS StatefulSet here and publish bucket names:

- `stage-media`
- `demo-media`

Wire `OBJECT_STORAGE_ENDPOINT` in `kubernetes/clusters/internal/contracts/media/*` once the endpoint is stable. Bucket IAM / access keys are delivered as SealedSecrets into `dios-stage` / `dios-demo` (`media-infrastructure-credentials`).
