# ClamAV

Platform antivirus scanner. Not embedded into Media workers.

| Environment | Namespace | Endpoint |
| --- | --- | --- |
| Stage | `platform-security-stage` | `clamav.platform-security-stage.svc.cluster.local:3310` |
| Demo | `platform-security-demo` | `clamav.platform-security-demo.svc.cluster.local:3310` |

Image: `docker.io/clamav/clamav:1.4.7`.

## First boot / CDN rate limits

`freshclam` downloads signature DBs from the ClamAV CDN. Parallel Stage+Demo pulls from one egress IP often get **429/403** and a multi-hour cool-down. Until Stage PVC has databases:

1. Demo overlay keeps `replicas: 0`
2. Bring Stage up first; wait until Ready
3. Set demo replicas back to `1` in `overlays/demo/kustomization.yaml`

`clamd` has no auth — never expose via Ingress/NodePort. NetworkPolicy allows only pods labeled `dios.internal/role=media-ingestion-worker` from the matching environment namespace.

Fail closed in Media: scan errors / size limit exceeded / unavailable scanner must not mark assets READY.
