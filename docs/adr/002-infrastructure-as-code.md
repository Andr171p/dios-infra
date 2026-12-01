# ADR-002 — Infrastructure as Code

## Status

Accepted

## Context

Manual host and cluster changes drift and cannot be reviewed or recovered reliably.

## Decision

Describe desired infrastructure state in `dios-infra` (Ansible, Helm values, Kustomize, Argo CD Applications). Minimize manual kubectl/SQL changes; prefer PRs.

## Consequences

Reviewable changes, Git history as audit trail, Argo CD reconciliation. Emergency hotfixes must be followed by a PR that captures the lasting state.
