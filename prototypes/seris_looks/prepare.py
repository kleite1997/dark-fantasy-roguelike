"""Cuts the drawings and paints the textures main.gd uses. Run from the repo root:
python prototypes/seris_looks/prepare.py <seris-64-views/set> <R4a.png> <R4c.png>

A: the 64x64 sprite, regraded. B: the approved full-size design, reduced to 140 px and 40 colours, scythe added.
"""
import sys
from math import cos, sin, pi
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).parent
ART = HERE / "art"
SET, R4A, R4C = map(Path, sys.argv[1:4])


def blur(a, n):
    for _ in range(n):
        a = (a + np.roll(a, 1, 0) + np.roll(a, -1, 0) + np.roll(a, 1, 1) + np.roll(a, -1, 1)) / 5
    return a


def relight(im, from_behind, depth, keep):
    """Night-stone grade: dusty colours, cold light from the pale sky on one side, embers on the other."""
    a = np.asarray(im.convert("RGBA")).astype(float) / 255
    rgb, al = a[..., :3], (a[..., 3] > .5).astype(float)
    glow = (rgb[..., 1] > .55) & (rgb[..., 1] > rgb[..., 0] * 1.15)  # the lantern keeps its own light
    luma = (rgb @ [.3, .59, .11])[..., None]
    out = luma + (rgb - luma) * .74
    out = out ** 1.18 * keep * [.93, .95, 1.04]
    h = blur(al, depth)
    gy, gx = np.gradient(h)
    n = np.stack([-gx, -gy], -1) * depth
    away = 1.0 if from_behind else -1.0
    cold = np.clip(n @ [.55 * away, -.8], 0, 1)[..., None]
    warm = np.clip(n @ [-.95 * away, -.1], 0, 1)[..., None]
    y = np.linspace(1.08, .72, a.shape[0])[:, None, None]
    out = out * y + cold * (out * 1.5 + .05) * [.8, .92, 1.1] * (1.3 if from_behind else .5) + warm * (out * 1.5 + .04) * [1.25, .6, .28] * .9
    out[glow] = rgb[glow]
    return Image.fromarray((np.dstack([np.clip(out, 0, 1), al]) * 255).astype(np.uint8))


def scythe(im, hand, foot, top, side, u):
    """Haft behind the hand, blade curving away from the head. u = pixel unit."""
    d = ImageDraw.Draw(im)
    lean = (hand[0] - foot[0]) / max(1, foot[1] - hand[1])
    tip = (foot[0] + lean * (foot[1] - top), top)
    for w, c in ((4 * u, "#160b10"), (2 * u, "#4a2a26"), (u, "#6d4334")):
        d.line([foot, tip], fill=c, width=int(w))
    outer, inner = [], []
    for k in range(25):
        t = k / 24
        x = tip[0] + side * (t * 47) * u
        y = tip[1] + (3 - 9 * sin(t * pi * .55) + 33 * t ** 2.4) * u
        outer.append((x, y))
        inner.append((x - side * t * 2 * u, y + (10 * (1 - t) ** .7) * u))
    d.polygon(outer + inner[::-1], fill="#8b8f96", outline="#160b10")
    d.line([(x, y + u) for x, y in outer[2:]], fill="#c9cdc9", width=int(u))
    d.line([(x, y - u) for x, y in inner[1:-3]], fill="#e9ece4", width=int(u))
    d.rectangle([tip[0] - 4 * u, tip[1] - 4 * u, tip[0] + 4 * u, tip[1] + 9 * u], fill="#8a6330", outline="#160b10")
    d.rectangle([tip[0] - 2 * u, tip[1] - 2 * u, tip[0], tip[1] + 6 * u], fill="#c79a4e")


def adult(path, height, hand, name, from_behind):
    src = Image.open(path).convert("RGBA")
    src = src.crop(src.getbbox())
    k = height / src.height
    small = src.convert("RGBa").resize((round(src.width * k), height), Image.LANCZOS).convert("RGBA")
    pad = (60, 45)
    im = Image.new("RGBA", (small.width + 120, height + pad[1] + 4))
    hx, hy = pad[0] + hand[0] * small.width, pad[1] + hand[1] * height
    front = Image.new("RGBA", im.size)
    front.paste(small, pad)
    scythe(im, (hx, hy), (hx + (5 if hand[0] > .5 else -5), im.height - 8), 14, 1 if hand[0] > .5 else -1, 1)
    im.alpha_composite(front)
    d = ImageDraw.Draw(im)  # fingers closed around the haft
    s = 1 if hand[0] > .5 else -1
    skin = ["#7a4a44", "#d9a48e", "#f0c4ac"]
    d.rectangle([hx - 3, hy - 3, hx + 3, hy + 4], fill=skin[1], outline="#2a1418")
    for f in range(3):
        d.line([hx - 2, hy - 2 + f * 2, hx + 2, hy - 2 + f * 2], fill=skin[2])
        d.line([hx - 2, hy - 1 + f * 2, hx + 1, hy - 1 + f * 2], fill=skin[0 if f == 1 else 1])
    a = np.asarray(im).copy()
    a[..., 3] = np.where(a[..., 3] > 120, 255, 0)
    solid = a[..., 3] > 0
    ring = ~solid & (np.roll(solid, 1, 0) | np.roll(solid, -1, 0) | np.roll(solid, 1, 1) | np.roll(solid, -1, 1))
    a[ring] = (20, 12, 16, 255)
    im = relight(Image.fromarray(a), from_behind, 5, .98)
    al = im.getchannel("A")
    lit = np.asarray(im)
    teal = (lit[..., 3] > 0) & (lit[..., 1].astype(int) > lit[..., 0].astype(int) + 25)
    im = im.convert("RGB").quantize(48, method=Image.MEDIANCUT, dither=Image.NONE).convert("RGBA")
    im.putalpha(al)
    out = np.asarray(im).copy()
    out[teal] = np.where(lit[teal][:, 1:2] > 190, [[205, 255, 232, 255]], [[70, 200, 165, 255]])
    im = Image.fromarray(out.astype(np.uint8))
    im.save(ART / f"{name}.png")
    print(name, im.size, small.size)


def small(file, name, from_behind):
    im = Image.open(SET / file).convert("RGBA").crop((20, 20, 134, 95))
    relight(im, from_behind, 3, .92).save(ART / f"{name}.png")


def stone(name, size, rows, cols, base, joint, seed, offset=True):
    """Coarse masonry that tiles: few tones, chipped joints, damp stains running down."""
    r = np.random.default_rng(seed)
    a = np.zeros((size, size, 3))
    h, w = size // rows, size // cols
    fine = blur(r.random((size, size)), 1)
    broad = blur(r.random((size, size)), 40)
    broad = (broad - broad.min()) / np.ptp(broad)
    for y in range(size):
        for x in range(size):
            row = y // h
            xx = (x + (w // 2 if offset and row % 2 else 0)) % size
            tone = .72 + .5 * np.random.default_rng(seed + row * 91 + xx // w).random()
            iy, ix = y % h, xx % w
            v = tone * (.8 + .45 * fine[y, x]) * (.62 + .7 * broad[y, x])
            if iy == 0 or ix == 0:
                v *= joint
            elif iy == 1 or ix == 1:
                v *= 1.28
            elif iy == h - 1 or ix == w - 1:
                v *= .78
            if (iy < 3 and ix < 3) and r.random() < .5:
                v *= .5
            a[y, x] = np.array(base) * v
    moss = (broad < .3) & (fine > .5)
    a[moss] = a[moss] * [.75, 1.0, .72]
    a = np.round(np.clip(a, 0, 1) * 24) / 24
    Image.fromarray((a * 255).astype(np.uint8)).save(ART / f"{name}.png")


ART.mkdir(exist_ok=True)
small("back_right_idle_scythe_full.png", "a_back", True)
small("front_right_hold_scythe_full.png", "a_front", False)
adult(R4C, 140, (.915, .475), "b_back", True)
adult(R4A, 140, (.075, .475), "b_front", False)
stone("floor", 128, 4, 4, (.36, .35, .34), .3, 3)
stone("wall", 128, 8, 4, (.38, .37, .37), .35, 7)
