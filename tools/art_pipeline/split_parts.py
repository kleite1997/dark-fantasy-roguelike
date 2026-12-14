"""Split a parts sheet (separate parts on a transparent background) into one PNG per part.

Parts are found as connected regions of alpha (gaps under `merge` px are bridged), sorted into rows
then left to right, and named from a names file (one name per part, same reading order).

Usage: python3 tools/art_pipeline/split_parts.py <sheet_alpha.png> <names.json> <out_dir>
Writes <out_dir>/<name>.png and <out_dir>/parts.json (name, box in sheet pixels, area).
"""
from __future__ import annotations

import json
import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image


def components(alpha: np.ndarray, merge: int = 3, min_area: int = 2000) -> list[dict]:
    m = alpha > 0
    for _ in range(merge):
        g = m.copy()
        g[1:] |= m[:-1]; g[:-1] |= m[1:]; g[:, 1:] |= m[:, :-1]; g[:, :-1] |= m[:, 1:]
        m = g
    h, w = m.shape
    lab = np.zeros((h, w), np.int32)
    found: list[dict] = []
    for y in range(h):
        for x in np.where(m[y] & (lab[y] == 0))[0]:
            if lab[y, x]:
                continue
            n = len(found) + 1
            lab[y, x] = n
            q = deque([(y, x)])
            ys: list[int] = []
            xs: list[int] = []
            while q:
                cy, cx = q.popleft()
                ys.append(cy); xs.append(cx)
                for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                    if 0 <= ny < h and 0 <= nx < w and m[ny, nx] and not lab[ny, nx]:
                        lab[ny, nx] = n
                        q.append((ny, nx))
            found.append({"label": n, "area": len(ys), "box": [min(xs), min(ys), max(xs) + 1, max(ys) + 1]})
    parts = [c for c in found if c["area"] >= min_area]
    for c in parts:
        c["mask"] = lab == c["label"]
    return parts


def reading_order(parts: list[dict]) -> list[dict]:
    """Group parts into rows by vertical overlap of their top edges, then sort each row left to right."""
    parts = sorted(parts, key=lambda c: c["box"][1])
    rows: list[list[dict]] = []
    for c in parts:
        if rows and c["box"][1] < min(p["box"][3] for p in rows[-1]) - 40:
            rows[-1].append(c)
        else:
            rows.append([c])
    return [c for row in rows for c in sorted(row, key=lambda c: c["box"][0])]


def main() -> None:
    sheet, names_path, out = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
    img = np.asarray(Image.open(sheet).convert("RGBA"))
    names: list[str] = json.loads(names_path.read_text())
    parts = reading_order(components(img[:, :, 3]))
    if len(parts) != len(names):
        sys.exit(f"found {len(parts)} parts, names file has {len(names)}")
    out.mkdir(parents=True, exist_ok=True)
    meta = []
    for name, c in zip(names, parts):
        x0, y0, x1, y1 = c["box"]
        crop = img[y0:y1, x0:x1].copy()
        crop[~c["mask"][y0:y1, x0:x1], 3] = 0
        Image.fromarray(crop).save(out / f"{name}.png")
        meta.append({"name": name, "box": [int(v) for v in c["box"]], "area": int(c["area"])})
    (out / "parts.json").write_text(json.dumps({"sheet": sheet.name, "parts": meta}, indent=2))
    print(f"{len(meta)} parts -> {out}")


if __name__ == "__main__":
    main()
