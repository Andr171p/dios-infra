# Storage

K3s ships `local-path` StorageClass. This overlay points node paths at `/var/lib/dios/local-path` (created by the Ansible `storage` role).

Use `storageClassName: local-path` for internal single-node PVCs. Production will replace this with a durable provisioner.
