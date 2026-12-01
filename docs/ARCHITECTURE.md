# DIOS Infrastructure Architecture

`dios-infra` is the platform repository for shared DIOS infrastructure. Product images and application workloads live in `dios-ci` / `dios-deployments`. Applications consume infrastructure through an [Infrastructure Contract](INFRASTRUCTURE_CONTRACT.md); they do not deploy PostgreSQL, Temporal, Kafka, or ClamAV themselves.

## Layers

| Layer | Responsibility |
| --- | --- |
| Application (`dios-deployments`) | Product APIs, workers, migration jobs |
| Platform (`dios-infra`) | Shared persistence, messaging, orchestration, security scanners, observability |
| Host | Linux, storage, networking, K3s |

## Repository layout

| Path | Purpose |
| --- | --- |
| `ansible/` | Host bootstrap: base OS, hardening, disks, K3s, optional runners |
| `terraform/` | Cloud / external resources when needed (kept minimal for the internal node) |
| `kubernetes/bootstrap/` | One-time GitOps controller install |
| `kubernetes/platform/` | Cluster capabilities: TLS, secrets, storage, networking, policies |
| `kubernetes/data/` | PostgreSQL, MongoDB, Redis, object storage |
| `kubernetes/messaging/` | RabbitMQ, Kafka |
| `kubernetes/orchestration/` | Temporal |
| `kubernetes/security/` | ClamAV and related scanners |
| `kubernetes/observability/` | Metrics, logs, traces |
| `kubernetes/disaster-recovery/` | Cross-cutting backup policy and verification |
| `kubernetes/clusters/` | Which components run where (App of Apps) |
| `recovery/` | Restore scripts, tests, runbooks |

**Rule:** a component directory describes *how* to deploy it; `clusters/` decides *where* it runs.

## Shared instance ≠ shared data

One PostgreSQL server may host many databases. One Temporal server may host many namespaces. Products keep microservice boundaries: no cross-reading of tables, only API / events / published contracts.

| Component | Sharing model | Isolation |
| --- | --- | --- |
| PostgreSQL | Shared instance | Database + role |
| MongoDB | Shared replica set | Database + user |
| Redis | Instance per environment (split further if needed) | Instance + ACL |
| RabbitMQ | Shared broker | Vhost + user |
| Kafka | Shared cluster | Topics + ACL + consumer groups |
| Temporal | Shared server | Namespace + task queues |
| Object storage | Shared S3 endpoint | Buckets + policies |
| ClamAV | Scanner per environment when memory allows | NetworkPolicy |
| Prometheus / Loki / Grafana | Shared | Labels + RBAC |

Demo and Stage are permanent environments with independent data and credentials. Destructive / load / infra-upgrade tests use temporary independent stacks. Production will have its own infrastructure, not shared with Stage.

## Delivery model

1. Host bootstrap (Ansible + K3s)
2. Install Argo CD once (`kubernetes/bootstrap`)
3. Root App of Apps (`kubernetes/clusters/internal`) reconciles the rest
4. Each component is a separate Argo CD Application
5. Product environments are delivered from `dios-deployments`

Sync waves help inside one Application. Across Applications, bootstrap readiness checks matter more than wave numbers alone.

## Bootstrap order

| Wave | Scope |
| --- | --- |
| 00 | Host: Linux, Ansible, K3s |
| 10 | GitOps: Argo CD |
| 20 | Platform: namespaces, storage, networking, secrets |
| 30 | Operators: CloudNativePG, Strimzi, RabbitMQ |
| 40 | Stateful services: PostgreSQL, MongoDB, Redis, Kafka |
| 50 | Resource provisioning: databases, users, vhosts, buckets, topics |
| 60 | Dependent services: Temporal, ClamAV |
| 70 | Observability |
| 80 | Application environments (via `dios-deployments`) |

## Namespaces (internal cluster)

```
argocd
cert-manager
sealed-secrets
cnpg-system
strimzi-system
rabbitmq-system
platform-data
platform-messaging
platform-workflows
platform-security-stage
platform-security-demo
observability
dios-stage
dios-demo
dios-test-*
```

## Related decisions

See [ADR index](adr/README.md).
