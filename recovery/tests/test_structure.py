"""Lightweight repository structure checks for dios-infra."""
from __future__ import annotations

import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


class StructureTests(unittest.TestCase):
    required = [
        "ansible/playbooks/site.yml",
        "kubernetes/clusters/internal/root-application.yaml",
        "kubernetes/clusters/internal/gitops/kustomization.yaml",
        "kubernetes/data/postgres/overlays/internal/kustomization.yaml",
        "kubernetes/security/clamav/overlays/stage/kustomization.yaml",
        "kubernetes/orchestration/temporal/values.yaml",
        "docs/ARCHITECTURE.md",
        "docs/INFRASTRUCTURE_CONTRACT.md",
        "docs/adr/001-shared-infrastructure.md",
    ]

    def test_required_paths_exist(self):
        missing = [p for p in self.required if not (ROOT / p).exists()]
        self.assertEqual(missing, [], f"missing paths: {missing}")

    def test_no_legacy_media_compose(self):
        self.assertFalse((ROOT / "media").exists())
        self.assertFalse((ROOT / "scripts" / "bootstrap.sh").exists())


if __name__ == "__main__":
    unittest.main()
