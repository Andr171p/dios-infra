# Roles

Managed PostgreSQL roles are declared on the Cluster CR via `overlays/internal/cluster-patch.yaml` (`spec.managed.roles`).

Schema grants after `REVOKE ALL ON SCHEMA public FROM PUBLIC` are applied by
`../provisioning/` (`postgres-product-grants` PostSync Job):

- Media: owner grants `USAGE, CREATE` to `*_migrator` and `USAGE` to `*_app`, plus default privileges on future tables/sequences
- KB / IAM / Messenger: owner grants `USAGE, CREATE` to `*_app`

Do not hand-patch grants on the node for routine onboarding; extend the provisioning script instead.
