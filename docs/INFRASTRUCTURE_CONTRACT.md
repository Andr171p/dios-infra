# Infrastructure Contract

Products receive endpoints, resource names, and credentials. They must not depend on which Operator or Helm chart provisioned those resources.

## Contract shape

Conceptual example for Media on Stage:

```yaml
service: media
environment: stage
dependencies:
  postgres:
    database: stage_media
  temporal:
    namespace: stage-media
  objectStorage:
    bucket: stage-media
  antivirus:
    provider: clamav
```

On the first iteration this is ordinary YAML + documentation, not a custom DSL.

## Ownership

| Concern | Owner |
| --- | --- |
| Deploy shared servers / operators | `dios-infra` |
| Create databases, roles, vhosts, topics, buckets, Temporal namespaces | `dios-infra` |
| Backup / restore of platform stores | `dios-infra` |
| Schema migrations (e.g. Alembic) | Product repository |
| Migration Job execution | `dios-deployments` |
| Runtime use of the resource | Application |

Applications must not create databases or manage platform users at startup.

## Connection delivery

Non-secret config is a ConfigMap in the product namespace. Credentials are a Secret in the same namespace. Example:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: media-infrastructure
  namespace: dios-stage
data:
  POSTGRES_HOST: postgres-shared-rw.platform-data
  POSTGRES_PORT: "5432"
  POSTGRES_DATABASE: stage_media
  TEMPORAL_ADDRESS: temporal-frontend.platform-workflows:7233
  TEMPORAL_NAMESPACE: stage-media
  CLAMAV_HOST: clamav.platform-security-stage
  CLAMAV_PORT: "3310"
```

`dios-deployments` mounts:

```yaml
envFrom:
  - configMapRef:
      name: media-infrastructure
  - secretRef:
      name: media-infrastructure-credentials
```

Secrets created by operators in `platform-data` are not directly mountable in `dios-stage`. Credentials must be explicitly projected into the application namespace. One Argo CD Application owns each ConfigMap/Secret.

## Naming conventions

| Resource | Pattern | Example |
| --- | --- | --- |
| PostgreSQL database | `{env}_{service}` | `stage_media` |
| PostgreSQL roles | `{env}_{service}_{purpose}` | `stage_media_app` |
| Temporal namespace | `{env}-{service}` | `stage-media` |
| Temporal task queue | `{workload}` | `ingestion` |
| RabbitMQ vhost | `/{env}/{service}` | `/stage/media` |
| Kafka topic | `{env}.{service}.{stream}` | `stage.media.events` |
| Object storage bucket | `{env}-{service}` | `stage-media` |
| Redis instance | `redis-{env}` | `redis-stage` |

## Infrastructure Definition of Done

Every long-lived infrastructure component should satisfy:

1. Pinned chart / image version
2. Reproducible declarative deploy
3. CPU and memory requests
4. Justified memory/CPU limits
5. Startup / readiness / liveness probes where applicable
6. Persistent storage when required
7. No plaintext secrets in Git
8. NetworkPolicy and least privilege
9. Prometheus metrics or exporter
10. Dashboard and meaningful alerts
11. Backup policy or explicit rationale for none
12. Verified recovery procedure
13. Documented upgrade procedure
14. Documented product onboarding path
