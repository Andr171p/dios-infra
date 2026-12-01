# Roles

Managed PostgreSQL roles are declared on the Cluster CR via `overlays/internal/cluster-patch.yaml` (`spec.managed.roles`).

Keep additional SQL grants / REVOKE CONNECT documentation here when product isolation rules grow beyond owner + app roles.
