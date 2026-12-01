# Argo CD bootstrap

Installed once by Ansible (`playbooks/bootstrap-gitops.yml`) from the pinned upstream `install.yaml`.

This directory only holds helpers applied after the upstream install (namespace labels, future RBAC fragments). The root App of Apps lives in `kubernetes/clusters/internal/root-application.yaml`.

Pinned version: **Argo CD v3.6.3**.
