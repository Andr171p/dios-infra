# ADR-001 — Shared infrastructure

## Status

Accepted

## Context

DIOS products need PostgreSQL, Temporal, messaging, and related services. Deploying a full stack per product on one internal server wastes capacity and couples infrastructure upgrades to application releases.

## Decision

Use shared infrastructure instances with logical isolation (databases, roles, namespaces, vhosts, topics, buckets). Products consume platform resources; they do not deploy those servers in normal delivery.

## Consequences

Independent application releases. Capacity and blast radius are shared, so isolation and NetworkPolicies matter. Production will later get its own infrastructure, separate from Stage.
