#!/usr/bin/env python3
import json
import sys
from pathlib import Path

REQUIRED_FIELDS = {"id", "name", "category", "tags", "videoURLString", "resolution", "license"}

def main() -> int:
    path = Path(__file__).resolve().parent.parent / "catalog.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    assert isinstance(data.get("version"), int), "version must be int"
    items = data.get("items")
    assert isinstance(items, list) and len(items) > 0, "items must be non-empty list"
    seen = set()
    for i, item in enumerate(items):
        missing = REQUIRED_FIELDS - set(item.keys())
        assert not missing, f"item[{i}] missing fields: {missing}"
        assert item["id"] not in seen, f"duplicate id: {item['id']}"
        seen.add(item["id"])
        url = item["videoURLString"]
        assert url.startswith("https://") or url.startswith("hikari://builtin/"), (
            f"item[{i}] videoURLString must use https:// or hikari://builtin/"
        )
    print(f"OK: {len(items)} catalog entries validated.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
