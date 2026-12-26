"""Read a pose drawn by an image model (green ground, magenta pole) back to 1x pixels in the set's palette.

The models keep the look but not an exact pixel grid, so every cell takes the palette colour most of it shows, at the
grid offset where cells are cleanest. Magenta stays in the file: it marks the haft for heavy_attack.py.

    python tools/art_pipeline/read_pose.py <take.png> <out.png> [--cell=14.69] [--like=<1x picture>]

--cell can bring a picture that was drawn a little larger or smaller to the others' size; --like takes the palette from an earlier 1x picture (the dark form has its own).
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

SRC = Path(__file__).resolve().parent / "seris_64_src"
PALETTE = [tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) for h in json.loads((SRC / "set.json").read_text())["palette"]]
MAGENTA = (255, 0, 255)


def oklab(rgb: np.ndarray) -> np.ndarray:
    c = np.asarray(rgb, float) / 255
    c = np.where(c > .04045, ((c + .055) / 1.055) ** 2.4, c / 12.92)
    lms = np.cbrt(c @ np.array([[.4122, .5363, .0514], [.2119, .6807, .1074], [.0883, .2817, .6300]]).T)
    return lms @ np.array([[.2104, 1.9780, .0259], [.7936, -2.4286, .7828], [-.0041, .4506, -.8087]])


def read(path: str, cell: float) -> np.ndarray:
    a = np.array(Image.open(path).convert("RGB")).astype(int)
    h, w, _ = a.shape
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    ground = (g - np.maximum(r, b) > 60) & (g > 150) & (np.maximum(r, b) < 140)
    pole = np.minimum(r, b) - g > 90
    near = ((oklab(a)[:, :, None] - oklab(np.array(PALETTE))[None, None]) ** 2).sum(-1).argmin(-1) + 2
    near[ground] = 0
    near[pole] = 1
    best = (0., None)
    for oy in np.arange(0, cell, 2.5):
        for ox in np.arange(0, cell, 2.5):
            fy, fx = (np.arange(h) - oy) / cell, (np.arange(w) - ox) / cell
            ys, xs = np.floor(fy).astype(int), np.floor(fx).astype(int)
            inner = (abs(fy % 1 - .5) < .36)[:, None] & (abs(fx % 1 - .5) < .36)[None]
            ys, xs = ys - ys.min(), xs - xs.min()
            votes = np.zeros((ys.max() + 1, xs.max() + 1, len(PALETTE) + 2))
            yy, xx = np.nonzero(inner)
            np.add.at(votes, (ys[yy], xs[xx], near[yy, xx]), 1)
            clean = (votes.max(-1) / np.maximum(votes.sum(-1), 1)).mean()
            if clean > best[0]:
                votes[..., 2:4] *= 1.25         # a thin outline wins a cell it only half fills
                best = (clean, votes.argmax(-1))
    cells = best[1]
    colors = np.array([(0, 0, 0, 0), MAGENTA + (255,)] + [c + (255,) for c in PALETTE], np.uint8)
    img = colors[cells]
    ys, xs = np.nonzero(img[..., 3])
    return img[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


if __name__ == "__main__":
    options = dict(a[2:].split("=", 1) for a in sys.argv[3:])
    if "like" in options:
        own = np.array(Image.open(options["like"]).convert("RGBA")).reshape(-1, 4)
        PALETTE = sorted({tuple(int(v) for v in c[:3]) for c in own if c[3]} - {MAGENTA}, key=sum)
    Image.fromarray(read(sys.argv[1], float(options.get("cell", 14.69)))).save(sys.argv[2])
