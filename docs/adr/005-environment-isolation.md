# ADR-005 — Environment isolation

## Status

Accepted

## Context

Stage and Demo must not share credentials or mutable data. Load and destructive tests must not break permanent environments.

## Decision

Permanent Demo/Stage share platform *servers* where appropriate but get separate databases, namespaces, buckets, Redis instances, ClamAV overlays, and credentials. Temporary test stacks are CI-managed with TTL and are not reconciled by the permanent App of Apps.

## Consequences

Slightly higher resource use; much safer operational boundaries. Two controllers must never manage the same objects.
