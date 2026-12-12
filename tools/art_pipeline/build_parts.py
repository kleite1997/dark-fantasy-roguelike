"""Layered source art -> cropped part PNGs + parts.json for the Godot ArtPuppet.

Input contract (tool-agnostic): one canvas per view, one layer per rig part, drawn in place. Today the
layers are SVG groups (seris_art.py); a PSD/Krita export or AI layer decomposition can feed the same step as
long as it produces one full-canvas RGBA image per part.

Usage: python tools/art_pipeline/build_parts.py [--character seris] [--scale 1.5]
Needs: Node + Playwright with the preinstalled Chromium (render.js), Pillow.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import tempfile

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
GAME = os.path.join(ROOT, "game")
PAD = 2


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--character", default="seris")
    ap.add_argument("--scale", type=float, default=1.5)
    a = ap.parse_args()
    rig_path = os.path.join(GAME, "data", "characters", a.character, "rig.json")
    rig = json.load(open(rig_path, encoding="utf-8"))
    src_dir = os.path.join(GAME, "assets", "characters", a.character, "source")
    out_dir = os.path.join(GAME, "assets", "characters", a.character, "parts")
    os.makedirs(out_dir, exist_ok=True)

    by_svg: dict[str, list[str]] = {}
    for p in rig["parts"]:
        by_svg.setdefault(p["svg"], []).append(p["name"])

    result = {"scale": a.scale, "parts": {}}
    with tempfile.TemporaryDirectory() as tmp:
        for view, names in by_svg.items():
            svg = os.path.join(src_dir, f"{a.character}_{view}.svg")
            subprocess.run(["node", os.path.join(HERE, "render.js"), svg, tmp, str(a.scale), *names], check=True)
            for n in names:
                img = Image.open(os.path.join(tmp, n + ".png")).convert("RGBA")
                bbox = img.getchannel("A").getbbox()
                if bbox is None:
                    raise SystemExit(f"part {n} is empty in {svg}")
                x0, y0 = max(bbox[0] - PAD, 0), max(bbox[1] - PAD, 0)
                x1, y1 = min(bbox[2] + PAD, img.width), min(bbox[3] + PAD, img.height)
                img.crop((x0, y0, x1, y1)).save(os.path.join(out_dir, n + ".png"), optimize=True)
                # origin and size in canvas pixels (texture pixels / scale)
                result["parts"][n] = {"origin": [x0 / a.scale, y0 / a.scale], "size": [(x1 - x0) / a.scale, (y1 - y0) / a.scale]}
                print(f"{n:12s} {x1 - x0:4d}x{y1 - y0:<4d} at ({x0 / a.scale:.1f}, {y0 / a.scale:.1f})")
    with open(os.path.join(out_dir, "parts.json"), "w", encoding="utf-8") as f:
        json.dump(result, f, indent=1)
    print("wrote", os.path.relpath(os.path.join(out_dir, "parts.json"), ROOT))


if __name__ == "__main__":
    main()
