# ADR-007 — Infrastructure contract

## Status

Accepted

## Context

If applications embed operator-specific connection details, replacing a shared PostgreSQL with a managed instance forces application rewrites.

## Decision

Expose stable logical resources (database name, Temporal namespace, bucket, ClamAV host) through ConfigMaps/Secrets in the product namespace. Document the contract in `docs/INFRASTRUCTURE_CONTRACT.md`.

## Consequences

Infrastructure can evolve behind stable names. Requires disciplined credential projection and clear ownership of each config object.
