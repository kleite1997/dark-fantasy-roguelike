"""Shared helpers for project hooks. Standard library only; works on Windows and Linux."""
import json
import os
import sys
from pathlib import Path


def read_input() -> dict:
    try:
        return json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return {}


def project_dir(data: dict) -> Path:
    return Path(os.environ.get("CLAUDE_PROJECT_DIR") or data.get("cwd") or ".").resolve()


def rel_path(data: dict, raw: str) -> str:
    """Project-relative POSIX path, or the absolute path if outside the project."""
    root = project_dir(data)
    p = Path(raw)
    if not p.is_absolute():
        p = root / p
    p = p.resolve()
    try:
        return p.relative_to(root).as_posix()
    except ValueError:
        return p.as_posix()


def block(reason: str) -> None:
    print(reason, file=sys.stderr)
    sys.exit(2)
