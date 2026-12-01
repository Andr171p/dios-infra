# ADR-003 — Independent lifecycle

## Status

Accepted

## Context

Releasing Media Service should not restart Temporal, PostgreSQL, or ClamAV. Infrastructure and applications change on different cadences.

## Decision

Keep infrastructure components as separate Argo CD Applications with their own versions and sync policies. Application Deployments live in `dios-deployments`.

## Consequences

Safer rolling upgrades and clearer ownership. Cross-component compatibility still needs explicit verification (for example Temporal schema vs server version).
