"""Place split parts on a common canvas and write ArtPuppet parts (PNGs + parts.json).

Input: a placement file (canvas size, draw order, per part centre `c`, scale `s`, rotation `rot` in degrees)
and the directory written by split_parts.py. Scale and rotation are baked into each exported PNG, so the
puppet uses texture scale 1 and each part's origin is its top-left corner on the canvas.

Usage: python3 tools/art_pipeline/assemble_parts.py <place.json> <parts_dir> <out_dir> [--preview out.png]
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

from PIL import Image


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("place")
    ap.add_argument("parts_dir")
    ap.add_argument("out_dir")
    ap.add_argument("--preview")
    a = ap.parse_args()
    place = json.loads(Path(a.place).read_text())
    out = Path(a.out_dir)
    out.mkdir(parents=True, exist_ok=True)
    canvas = Image.new("RGBA", tuple(place["canvas"]), (0, 0, 0, 0))
    meta: dict = {"scale": 1.0, "parts": {}}
    for name in place["order"]:
        p = place["parts"][name]
        im = Image.open(Path(a.parts_dir) / f"{name}.png").convert("RGBA")
        s = float(p["s"])
        k = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
        k = k.rotate(float(p["rot"]), expand=True, resample=Image.BICUBIC)
        bbox = k.getchannel("A").getbbox()
        x0 = round(p["c"][0] - k.width / 2)
        y0 = round(p["c"][1] - k.height / 2)
        k = k.crop(bbox)
        ox, oy = x0 + bbox[0], y0 + bbox[1]
        k.save(out / f"{name}.png")
        canvas.alpha_composite(k, (ox, oy))
        meta["parts"][name] = {"origin": [ox, oy], "size": [k.width, k.height]}
    (out / "parts.json").write_text(json.dumps(meta, indent=1))
    if a.preview:
        canvas.save(a.preview)
    print(f"{len(meta['parts'])} parts -> {out}")


if __name__ == "__main__":
    main()
