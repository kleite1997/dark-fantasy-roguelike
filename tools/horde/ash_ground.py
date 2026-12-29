"""Coarse tiling ground texture for the Horde Lab (dead grass and ash). python tools/horde/ash_ground.py"""
import os
import numpy as np
from PIL import Image

N = 96
rng = np.random.default_rng(7)
TONES = np.array([[38, 38, 38], [48, 48, 46], [58, 58, 53], [70, 69, 60], [88, 85, 70]], float)


def smooth(cells: int) -> np.ndarray:
    g = rng.random((cells, cells))
    at = np.arange(N) * cells / N
    i, f = at.astype(int), at % 1
    f = f * f * (3 - 2 * f)
    a = g[i][:, i] * (1 - f)[None] + g[i][:, (i + 1) % cells] * f[None]
    b = g[(i + 1) % cells][:, i] * (1 - f)[None] + g[(i + 1) % cells][:, (i + 1) % cells] * f[None]
    return a * (1 - f)[:, None] + b * f[:, None]


v = smooth(4) * .5 + smooth(12) * .35 + rng.random((N, N)) * .28
tone = np.clip(((v - v.min()) / (v.max() - v.min()) * 5.2 - .3).astype(int), 0, 4)
for _ in range(230):  # blades of dead grass: short upright strokes
    x, y, c = rng.integers(N), rng.integers(N), rng.integers(2, 5)
    for k in range(rng.integers(2, 5)):
        tone[(y + k) % N, (x + (k > 2)) % N] = c
    tone[(y + 4) % N, x] = 0
out = os.path.join(os.path.dirname(__file__), "..", "..", "game", "assets", "looks", "ash_ground.png")
Image.fromarray(TONES[tone].astype(np.uint8)).save(out)
