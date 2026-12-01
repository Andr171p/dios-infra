# ADR-006 — Recoverability first

## Status

Accepted

## Context

A single-node internal cluster cannot provide meaningful multi-AZ HA. Fake distributed modes for Loki/Tempo add complexity without resilience.

## Decision

Prefer verified backup/restore over simulated high availability. Use single-binary / monolithic modes for observability on the internal node. Require restore tests for stateful platform components.

## Consequences

Simpler topology, honest RTO/RPO expectations, mandatory recovery automation and runbooks.
