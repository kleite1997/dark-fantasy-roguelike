"""Writes game/data/build.json with the current git commit, so replays and telemetry name their build.
Usage: python tools/stamp_build.py   (run before exporting a build)"""
import json
import os
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sha = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip() or "dev"
dirty = subprocess.run(["git", "status", "--porcelain", "--", "game"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
info = {"commit": sha + ("-dirty" if dirty else "")}
with open(os.path.join(ROOT, "game", "data", "build.json"), "w") as f:
    json.dump(info, f)
print(info)
