#!/usr/bin/env python3
"""Print status of the newest Job whose name contains 'migrate'."""
from __future__ import annotations

import json
import sys


def main() -> None:
    data = json.load(sys.stdin)
    jobs = [
        j
        for j in data.get("items", [])
        if "migrate" in j.get("metadata", {}).get("name", "")
    ]
    if not jobs:
        print("none")
        return
    job = sorted(
        jobs, key=lambda item: item.get("metadata", {}).get("creationTimestamp", "")
    )[-1]
    status = job.get("status", {})
    name = job["metadata"]["name"]
    print(
        f"{name} succeeded={status.get('succeeded', 0)} failed={status.get('failed', 0)}"
    )


if __name__ == "__main__":
    main()
