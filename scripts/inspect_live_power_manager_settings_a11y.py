#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# ///

from __future__ import annotations

import sys
from collections import deque
import importlib.util


def fail(msg: str, code: int = 1) -> None:
    print(msg, file=sys.stderr)
    raise SystemExit(code)


if importlib.util.find_spec("gi") is None:
    fail("Missing Python GI bindings. Install system packages for PyGObject/AT-SPI and rerun.")

import gi  # type: ignore

try:
    gi.require_version("Atspi", "2.0")
except ValueError as exc:
    fail(f"AT-SPI GI namespace unavailable: {exc}")

from gi.repository import Atspi  # type: ignore


def children(node):
    try:
        n = node.get_child_count()
    except Exception:
        return []
    out = []
    for i in range(n):
        try:
            out.append(node.get_child_at_index(i))
        except Exception:
            pass
    return out


def state_names(node) -> list[str]:
    try:
        state_set = node.get_state_set()
        return [Atspi.state_type_get_name(s) for s in state_set.get_states()]
    except Exception:
        return []


def walk(root):
    q = deque([(root, 0, "root")])
    while q:
        node, depth, path = q.popleft()
        yield node, depth, path
        for idx, child in enumerate(children(node)):
            q.append((child, depth + 1, f"{path}/{idx}:{child.get_role_name()}:{child.get_name()}"))


def find_settings_root():
    desktop = Atspi.get_desktop(0)
    for app in children(desktop):
        app_name = (app.get_name() or "").lower()
        app_children = children(app)
        if "xfce4-power-manager-settings" in app_name:
            return app, app_children[0] if app_children else app
        for child in app_children:
            child_name = (child.get_name() or "").lower()
            if "power manager" in child_name:
                return app, child
    return None, None


app, root = find_settings_root()
if root is None:
    fail("No running xfce4-power-manager-settings dialog found in AT-SPI tree.")

print(f"APP: {app.get_name()} ({app.get_role_name()})")
print(f"ROOT: {root.get_name()} ({root.get_role_name()})")

needles = [
    "pre-blank",
    "command to run before blanking",
    "leave empty to disable",
    "pre-blank-command-entry",
]

matches = []
for node, depth, path in walk(root):
    try:
        name = node.get_name() or ""
        desc = node.get_description() or ""
        role = node.get_role_name() or ""
    except Exception:
        continue
    haystack = f"{name}\n{desc}\n{role}".lower()
    if any(n in haystack for n in needles):
        matches.append(
            {
                "depth": depth,
                "path": path,
                "role": role,
                "name": name,
                "description": desc,
                "states": state_names(node),
            }
        )

print(f"MATCH_COUNT: {len(matches)}")
if not matches:
    fail("Did not find any live accessibility nodes matching the pre-blank field.")

for idx, match in enumerate(matches, 1):
    print(f"--- MATCH {idx} ---")
    print(f"role: {match['role']}")
    print(f"name: {match['name']!r}")
    print(f"description: {match['description']!r}")
    print(f"states: {', '.join(match['states'])}")
    print(f"path: {match['path']}")
