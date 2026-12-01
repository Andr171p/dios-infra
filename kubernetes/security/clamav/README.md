# ClamAV

Platform antivirus scanner. Not embedded into Media workers.

| Environment | Namespace | Endpoint |
| --- | --- | --- |
| Stage | `platform-security-stage` | `clamav.platform-security-stage.svc.cluster.local:3310` |
| Demo | `platform-security-demo` | `clamav.platform-security-demo.svc.cluster.local:3310` |

`clamd` has no auth — never expose via Ingress/NodePort. NetworkPolicy allows only pods labeled `dios.internal/role=media-ingestion-worker` from the matching environment namespace.

Fail closed in Media: scan errors / size limit exceeded / unavailable scanner must not mark assets READY.
