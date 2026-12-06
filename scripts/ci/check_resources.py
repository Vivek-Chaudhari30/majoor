#!/usr/bin/env python3
"""Offline checks for the model resources (no API key, no network).

- Tools.json parses, every tool has a unique name, and strict schemas list every
  property in `required` with additionalProperties false (OpenAI rejects them otherwise).
- SystemPrompt.txt exists and isn't empty.
- Every case in evals/cases.json names a tool that exists (or "say"),
  including its `also_accept` routes.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
errors: list[str] = []

tools = json.loads((ROOT / "Majoor/Resources/Tools.json").read_text())
names: set[str] = set()
for t in tools:
    fn = t.get("function", {})
    name = fn.get("name")
    if not name:
        errors.append(f"Tools.json: tool without a name: {t}")
        continue
    if name in names:
        errors.append(f"Tools.json: duplicate tool {name}")
    names.add(name)
    params = fn.get("parameters", {})
    if fn.get("strict"):
        props = set(params.get("properties", {}))
        required = set(params.get("required", []))
        if props != required:
            errors.append(f"Tools.json: {name} is strict but required != properties ({sorted(props ^ required)})")
        if params.get("additionalProperties") is not False:
            errors.append(f"Tools.json: {name} is strict but additionalProperties isn't false")

if not (ROOT / "Majoor/Resources/SystemPrompt.txt").read_text().strip():
    errors.append("SystemPrompt.txt is empty")

cases = json.loads((ROOT / "evals/cases.json").read_text())
valid = names | {"say"}
for i, c in enumerate(cases):
    for key in ("transcript", "expected_behavior"):
        if not c.get(key):
            errors.append(f"cases.json[{i}]: missing {key}")
    routes = [c.get("expected_behavior")] + list(c.get("also_accept", []) or [])
    for r in routes:
        r = r.get("tool") if isinstance(r, dict) else r
        if r and r not in valid:
            errors.append(f"cases.json[{i}] ({c.get('transcript', '')[:40]!r}): unknown tool {r}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"OK: {len(names)} tools, {len(cases)} eval cases")
