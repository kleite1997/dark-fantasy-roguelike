"""How well bodies stand out: for each still, compares the light just inside their outline with the light just outside it.

python tools/vale/contrast.py STILL.png MASK.png [STILL MASK ...]
MASK is the same frame taken with --mask=him or --mask=foes (bodies on flat green). Prints, per pair: how much of the
outline is parted from what is behind it by at least 6 of 255 (that can be told apart in the dark), the same counting
colour as well as light (any of red, green, blue apart by 9), the middle difference in light,
the mean light of the whole still, and the share of near-white pixels along the outline (drawn-on edges).
"""
import sys

import numpy as np
from PIL import Image


def _grown(mask: np.ndarray, by: int) -> np.ndarray:
    for _ in range(by):
        up = mask.copy()
        up[1:] |= mask[:-1]
        up[:-1] |= mask[1:]
        up[:, 1:] |= mask[:, :-1]
        up[:, :-1] |= mask[:, 1:]
        mask = up
    return mask


def _blur(a: np.ndarray, r: int) -> np.ndarray:
    pad = np.pad(a, ((r + 1, r), (r + 1, r)), mode="edge").cumsum(0).cumsum(1)
    n = 2 * r + 1
    return pad[n:, n:] - pad[:-n, n:] - pad[n:, :-n] + pad[:-n, :-n]


def measure(still: str, mask: str) -> tuple[float, float, float, float, float]:
    rgb = np.asarray(Image.open(still).convert("RGB")).astype(np.float32)
    m = np.asarray(Image.open(mask).convert("RGB")).astype(np.int16)
    body = ~((m[..., 1] - np.maximum(m[..., 0], m[..., 2])) > 100)
    light = rgb @ np.array([0.299, 0.587, 0.114], np.float32)
    inner = body & _grown(~body, 5)
    outer = ~body & _grown(body, 5)
    edge = body & _grown(~body, 1)
    r = 7
    n_in = np.maximum(1, _blur(inner.astype(np.float64), r))
    n_out = np.maximum(1, _blur(outer.astype(np.float64), r))

    def apart(a: np.ndarray) -> np.ndarray:
        a = a.astype(np.float64)
        return np.abs(_blur(np.where(inner, a, 0.0), r) / n_in - _blur(np.where(outer, a, 0.0), r) / n_out)[edge]

    diff = apart(light)
    hue = np.maximum.reduce([apart(rgb[..., c]) for c in range(3)])
    white = (rgb.min(axis=2) > 150)[inner]
    return float((diff >= 6).mean() * 100), float(((diff >= 6) | (hue >= 9)).mean() * 100), float(np.median(diff)), float(light.mean()), float(white.mean() * 100)


if __name__ == "__main__":
    print(f"{'still':44} {'parted %':>9} {'+colour %':>9} {'middle':>7} {'picture':>8} {'white %':>8}")
    for i in range(1, len(sys.argv) - 1, 2):
        parted, colour, middle, mean, white = measure(sys.argv[i], sys.argv[i + 1])
        print(f"{sys.argv[i][-44:]:44} {parted:9.1f} {colour:9.1f} {middle:7.1f} {mean:8.1f} {white:8.2f}")
