"""Tiling pixel textures for the Vale: earth, cobbles, cut stone, raw stone, bark. python tools/vale/ground_and_stone.py
Drawn at 48 px per metre, few tones each, cold shadows and warm lights, so they sit next to Seris's own pixels."""
import os
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "game", "assets", "looks")
rng = np.random.default_rng(11)


def noise(n: int, cells: int) -> np.ndarray:
    g = rng.random((cells, cells))
    at = np.arange(n) * cells / n
    i, f = at.astype(int), at % 1
    f = f * f * (3 - 2 * f)
    a = g[i][:, i] * (1 - f) + g[i][:, (i + 1) % cells] * f
    b = g[(i + 1) % cells][:, i] * (1 - f) + g[(i + 1) % cells][:, (i + 1) % cells] * f
    return a * (1 - f)[:, None] + b * f[:, None]


def cloud(n: int, *cells: int) -> np.ndarray:
    v = sum(noise(n, c) * 0.6 ** k for k, c in enumerate(cells))
    return (v - v.min()) / (v.max() - v.min())


def paint(v: np.ndarray, tones: list[str], name: str) -> None:
    rgb = np.array([[int(t[i:i + 2], 16) for i in (0, 2, 4)] for t in tones], np.uint8)
    i = np.clip((v * len(tones)).astype(int), 0, len(tones) - 1)
    Image.fromarray(rgb[i]).save(os.path.join(OUT, name + ".png"))


def cells(n: int, count: int, jitter: float) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Rounded cells on a jittered grid: distance to the border, id, and offset from the middle."""
    k = n / count
    px, py = np.meshgrid(np.arange(count), np.arange(count))
    x = ((px + 0.5 + (py % 2) * 0.5 + (rng.random(px.shape) - .5) * jitter) * k).ravel()
    y = ((py + 0.5 + (rng.random(px.shape) - .5) * jitter) * k).ravel()
    X, Y = np.meshgrid(np.arange(n), np.arange(n))
    dx = (X[..., None] - x + n / 2) % n - n / 2
    dy = (Y[..., None] - y + n / 2) % n - n / 2
    d = np.sqrt(dx ** 2 + dy ** 2)
    o = np.argsort(d, axis=2)
    a, b = o[..., 0], o[..., 1]
    near = np.take_along_axis(d, o[..., :2], 2)
    return near[..., 1] - near[..., 0], a, np.take_along_axis(dx, a[..., None], 2)[..., 0], np.take_along_axis(dy, a[..., None], 2)[..., 0]


def earth() -> None:
    n = 192
    v = cloud(n, 3, 9, 24) * .62 + rng.random((n, n)) * .2
    for _ in range(620):  # roots, straw and grit
        x, y, up = rng.integers(n), rng.integers(n), rng.random() < .6
        for k in range(rng.integers(2, 7)):
            v[(y + (k // 2 if up else 0)) % n, (x + k) % n] += .16 if up else -.2
    for _ in range(150):  # pebbles: lit top, dark foot
        x, y, r = rng.integers(n), rng.integers(n), rng.integers(1, 3)
        for j in range(-r, r + 1):
            for i in range(-r - 1, r + 2):
                if i * i + j * j * 1.6 <= (r + .5) ** 2:
                    v[(y + j) % n, (x + i) % n] = .92 if j < 0 else .62
        v[(y + r + 1) % n, np.arange(x - r, x + r + 1) % n] = 0
    paint(v, ["15131a", "1e1b20", "292425", "352f2b", "443b31", "574b3a", "736552"], "vale_earth")


def cobble() -> None:
    n = 192
    edge, who, dx, dy = cells(n, 12, .55)
    tone = rng.random(200)[who]
    v = .34 + tone * .3 + cloud(n, 10, 30) * .16 - (dy * .5 + dx * .28) * .028  # rounded: lit from above left
    v = np.where(edge < 2.4, .1 + cloud(n, 20) * .1, np.where(edge < 4.0, v - .13, v))
    paint(v, ["121118", "1c1a22", "2a272e", "3a363b", "4b4648", "605956", "7b7268"], "vale_cobble")


def cut_stone() -> None:
    n = 192
    v = np.zeros((n, n))
    grit = cloud(n, 6, 20, 60)
    y = 0
    rows = [30, 22, 34, 24, 28, 32, 22]  # courses of different height
    for r, tall in enumerate(rows):
        x = int(rng.integers(0, 40))
        end = x + n
        while x < end:
            wide = int(rng.integers(30, 66))
            if end - x - wide < 24:
                wide = end - x
            tone = .36 + rng.random() * .26
            for j in range(tall):
                for i in range(wide):
                    p = tone + (grit[(y + j) % n, (x + i) % n] - .5) * .42
                    if j == 0 or i == 0:
                        p = .04
                    elif j == 1 or i == 1:
                        p += .16
                    elif j == tall - 1 or i == wide - 1:
                        p -= .16
                    if min(i, wide - i) + min(j, tall - j) < 3 + int(tone * 9) % 4:  # worn corners
                        p = .08
                    v[(y + j) % n, (x + i) % n] = p
            if rng.random() < .4:  # a crack
                cx, cy = x + rng.integers(6, wide - 5), y + 1
                for j in range(int(tall * rng.uniform(.4, .95))):
                    v[(cy + j) % n, cx % n] = .06
                    cx += rng.integers(-1, 2)
            x += wide
        y += tall
    paint(v, ["111119", "1b1b25", "292933", "393941", "4b4a4e", "605d5b", "7a746c"], "vale_cut_stone")


def raw_stone() -> None:
    n = 128
    v = cloud(n, 4, 11, 30, 64) * .78 + .06
    v += (np.roll(v, 1, 0) - v) * -1.5  # light from above picks out the grain
    for _ in range(26):
        x, y = rng.integers(n), rng.integers(n)
        for k in range(rng.integers(6, 22)):
            v[y % n, x % n] = .05
            v[(y + 1) % n, x % n] += .12
            x += 1
            y += rng.integers(-1, 2)
    paint(v, ["14141b", "201f27", "2e2d34", "3f3d41", "534f4f", "6a645e", "857c70"], "vale_raw_stone")


earth()
cobble()
cut_stone()
raw_stone()
