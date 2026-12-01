# ADR-004 — Operator-first for complex stateful systems

## Status

Accepted

## Context

PostgreSQL, Kafka, and RabbitMQ have non-trivial lifecycle: failover, upgrades, users, topics. Hand-rolled StatefulSets reimplement that poorly.

## Decision

Prefer upstream Operators (CloudNativePG, Strimzi, RabbitMQ Cluster Operator) and official Helm charts (Temporal, Grafana stack). Use raw manifests for simple components (ClamAV). Do not write a custom Helm chart for every service.

## Consequences

Faster maturity for stateful ops. Operator CRD upgrades become part of the change process and must be tested.
