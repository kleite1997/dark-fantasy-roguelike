"""The heavy scythe attack, front-right, built from drawn key poses (seris_64_src/heavy, see read_pose.py).

The model draws the body only; the approved scythe goes through the fists here, and everything that moves by itself
is worked out per tick: hair and coat drag behind and settle, stones and sparks fly and fall under gravity, dust
slows down in the air, the arc burns up. Same input, same frames.

    python tools/art_pipeline/heavy_attack.py --gif=/tmp/heavy.gif [--old]     # --old puts the first version beside it
"""
import json
import math
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from animate_set import GOLD, HAFT, INK, IVORY, MINT, ROOT, SRC, TEAL, DEEP, load

W, H, FLOOR = 240, 150, 128
WHITE, DARK = (0xf4, 0xff, 0xf6, 255), (0x1f, 0x6f, 0x6b, 255)
DUST = [(0x9a, 0x92, 0xa8, 255), (0x70, 0x68, 0x84, 255), (0x4a, 0x44, 0x60, 255)]
HIT = 25

# --- the drawn poses: where they stand, the two fists, the haft's direction, reach past the leading fist and butt
# behind the other, and the parts that hang loose: (x0, y0, x1, y1, where it is fastened)
POSES = {
    "p1_windup": dict(x=60, fists=[(16, 19), (20, 23)], axis=(-.66, -.75), reach=33, butt=8,
                      loose=[(47, 12, 62, 38, 46, 22), (42, 36, 71, 56, 38, 46)]),
    "p2_leap": dict(x=84, up=8, fists=[(21, 15), (26, 18)], axis=(-.55, -.83), reach=36, butt=5,
                    loose=[(0, 34, 21, 52, 23, 36), (0, 49, 22, 68, 28, 50)]),
    "p3_strike": dict(x=84, fists=[(62, 24), (44, 24)], axis=(1., .0), reach=30, butt=9,
                      loose=[(7, 6, 32, 23, 36, 14), (0, 26, 31, 42, 34, 32)]),
    "p4_impact": dict(x=88, fists=[(62, 41), (43, 37)], axis=(.978, .208), reach=27, butt=9,
                      loose=[(17, 0, 38, 22, 42, 14), (0, 19, 28, 35, 31, 30)]),
    "p5_recover": dict(x=74, fists=[(33, 34), (18, 32)], axis=(.993, .118), reach=33, butt=8,
                       loose=[(45, 12, 59, 30, 42, 18), (38, 36, 63, 52, 36, 38)]),
}


def noise(x: np.ndarray, y: np.ndarray, seed: int) -> np.ndarray:
    """Smooth value noise, 0 to 1."""
    xi, yi = np.floor(x).astype(np.int64), np.floor(y).astype(np.int64)
    fx, fy = x - xi, y - yi
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)

    def at(a, b):
        n = (a * 374761393 + b * 668265263 + seed * 982451653) & 0xffffffff
        n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
        return ((n ^ (n >> 16)) & 0xffff) / 65535
    top = at(xi, yi) * (1 - fx) + at(xi + 1, yi) * fx
    low = at(xi, yi + 1) * (1 - fx) + at(xi + 1, yi + 1) * fx
    return top * (1 - fy) + low * fy


YY, XX = np.mgrid[0:H, 0:W].astype(float)


def paint(img: np.ndarray, mask: np.ndarray, color: tuple) -> None:
    img[mask] = color


def drag(img: np.ndarray, loose: list, swing: tuple) -> np.ndarray:
    """Hair and coat pulled by (x, y) pixels at their tips, less towards where they are fastened."""
    out = img.copy()
    for x0, y0, x1, y1, ax, ay in loose:
        part = img[y0:y1, x0:x1].copy()
        out[y0:y1, x0:x1] = 0
        far = max(math.hypot(x - ax, y - ay) for x in (x0, x1) for y in (y0, y1))
        near = min(abs(x0 - ax), abs(x1 - ax))
        for y in range(max(0, y0 - 5), min(img.shape[0], y1 + 5)):
            for x in range(max(0, x0 - 6), min(img.shape[1], x1 + 6)):
                k = max(0., (math.hypot(x - ax, y - ay) - near) / (far - near)) ** 1.3
                wave = math.sin(k * 5.) * .25 * abs(swing[1])
                sx, sy = round(x - swing[0] * k), round(y - swing[1] * k - wave)
                if x0 <= sx < x1 and y0 <= sy < y1 and part[sy - y0, sx - x0, 3]:
                    if not (x0 <= x < x1 and y0 <= y < y1) and out[y, x, 3]:
                        continue
                    out[y, x] = part[sy - y0, sx - x0]
    return out


HEAD = None


def scythe(grip: tuple, axis: tuple, reach: float, butt: float, hot: float) -> np.ndarray:
    """The approved scythe in the picture plane: blade root `reach` past the grip, blade on the side it cuts to."""
    global HEAD
    if HEAD is None:
        src = load("scythe_1x")
        src[(src[..., :3] == INK[:3]).all(-1)] = 0
        HEAD = np.zeros((22, 30, 4), np.uint8)
        HEAD[:10] = src[:10, :30]
        HEAD[10:22, :14] = src[10:22, :14]
    img = np.zeros((H, W, 4), np.uint8)
    ax, ay = axis
    bx, by = -ay, ax
    for i in range(int(-butt * 2), int(reach * 2)):
        x, y = round(grip[0] + ax * i / 2), round(grip[1] + ay * i / 2)
        if 0 <= x < W and 0 <= y < H:
            img[y, x] = GOLD if abs(i / 2 - reach + 24) < .3 or abs(i / 2 - reach + 40) < .3 else HAFT
    votes = np.zeros((H, W), int)
    best = np.zeros((H, W, 4), np.uint8)
    for sy in (-.33, .33, 0):
        for sx in (-.33, .33, 0):
            px, py = XX + sx - grip[0], YY + sy - grip[1]
            u = np.floor(26.5 - (px * bx + py * by)).astype(int)
            v = np.floor(6.5 + reach - (px * ax + py * ay)).astype(int)
            ok = (u >= 0) & (u < 30) & (v >= 0) & (v < 22)
            hit = np.zeros((H, W, 4), np.uint8)
            hit[ok] = HEAD[v[ok], u[ok]]
            solid = hit[..., 3] > 0
            votes += solid
            best[solid] = hit[solid]
    img[votes >= 4] = best[votes >= 4]
    if hot:                                  # the blade takes light before the cut
        blade = (votes >= 4) & (img[..., 0] > 0x80) & (img[..., 2] > 0x60)
        img[blade] = WHITE if hot > .6 else MINT
    solid = img[..., 3] > 0
    edge = np.zeros_like(solid)
    edge[1:] |= solid[:-1]
    edge[:-1] |= solid[1:]
    edge[:, 1:] |= solid[:, :-1]
    edge[:, :-1] |= solid[:, 1:]
    img[edge & ~solid] = TEAL if hot > .6 else INK
    return img


def figure(name: str, dx: int = 0, dy: int = 0, swing: tuple = (0, 0), hot: float = 0., lit: bool = False) -> np.ndarray:
    """A pose with the scythe in its fists. lit: the flash of the hit thrown on her."""
    p = POSES[name]
    cells = np.array(Image.open(SRC / "heavy" / (name + ".png")))
    pole = (cells[..., 0] == 255) & (cells[..., 1] == 0) & (cells[..., 2] == 255)
    for y, x in np.argwhere(pole):           # what the drawn pole hid: the nearest colour up or down, or nothing
        up = next((cells[q, x] for q in range(y, -1, -1) if not pole[q, x]), None)
        down = next((cells[q, x] for q in range(y, cells.shape[0]) if not pole[q, x]), None)
        cells[y, x] = up if up is not None and down is not None and up[3] and down[3] else (0, 0, 0, 0)
    pad = 8                                  # room for what swings past the edge of the drawing
    cells = np.pad(cells, ((pad, 0), (pad, pad), (0, 0)))
    cells = drag(cells, [tuple(v + pad for v in part) for part in p["loose"]], swing)
    h, w = cells.shape[:2]
    ox, oy = p["x"] + dx, FLOOR - h + pad + 1 - p.get("up", 0) + dy
    img = np.zeros((H, W, 4), np.uint8)
    img[oy - pad:oy - pad + h, ox - pad:ox - pad + w] = cells
    lead, back = p["fists"]
    gap = math.hypot(lead[0] - back[0], lead[1] - back[1])
    arm = scythe((ox + lead[0], oy + lead[1]), p["axis"], p["reach"], gap + p["butt"], hot)
    if name == "p4_impact":                  # the blade is in the ground
        arm[int(FLOOR + 9):] = 0
    keep = np.zeros((H, W), bool)
    for fx, fy in p["fists"]:
        keep |= (abs(XX - ox - fx) <= 3) & (abs(YY - oy - fy) <= 3)
    show = (arm[..., 3] > 0) & ~(keep & (img[..., 3] > 0))
    img[show] = arm[show]
    if lit:
        tone = img[..., :3].astype(int).sum(-1)
        solid = img[..., 3] > 0
        for low, color in ((0, DARK), (170, DEEP), (260, MINT), (400, WHITE)):
            paint(img, solid & (tone >= low), color)
    return img


# --- light
def arc(img: np.ndarray, center: tuple, radius: float, a0: float, a1: float, width: float, t: float, burn: float) -> None:
    """The cut: a broad crescent of fire from a0 to a1 (degrees, clockwise), white inside, ragged behind, eaten away
    as burn goes from 0 to 1."""
    dx, dy = XX - center[0], (YY - center[1]) / .94
    r = np.hypot(dx, dy)
    a = (np.degrees(np.arctan2(dy, dx)) - a0) % 360
    span = a1 - a0
    k = a / span                             # 0 at the tail, 1 at the blade
    inside = (a <= span)
    thick = width * np.sin(np.clip(k, 0, 1) * math.pi * .62) ** .8 * np.clip((1.04 - k) * span / 26, 0, 1) ** .5
    lick = (noise(a / 9 - t * .5, r / 9 + t * .2, 3) - .35) * thick * .9
    outer = radius + (noise(a / 14 - t * .35, r * 0 + t * .1, 7) - .5) * 5 * (1 + burn * 2)
    inner = outer - thick - lick
    d = (outer - r) / np.maximum(outer - inner, 1e-3)
    ash = noise(XX / 6 + t * .3, YY / 6 + t * .5, 11) * .6 + noise(XX / 2.6, YY / 2.6 + t * .4, 12) * .4
    alive = inside & (d >= 0) & (d <= 1) & (ash > burn * .95)
    heat = 1 - abs(d - .32) * 1.5 - burn * .85 + (ash - .5) * .35 + (k - .6) * .5
    for low, color in ((-9, DARK), (.05, DEEP), (.25, TEAL), (.45, MINT), (.66, WHITE)):
        paint(img, alive & (heat >= low), color)
    if burn > .15:                           # torn-off bits drift out along the cut
        rng = np.random.default_rng(5)
        for i in range(40):
            q = rng.random()
            rr = radius + rng.uniform(-8, 6) + burn * rng.uniform(4, 22)
            aa = math.radians(a0 + span * (.15 + .85 * q) + burn * 14)
            x, y = int(center[0] + rr * math.cos(aa)), int(center[1] + rr * math.sin(aa) * .94 - burn * 8 * rng.random())
            s = 1 if burn > .6 or rng.random() < .5 else 2
            if rng.random() > burn * .8 and 0 <= x < W - 2 and 0 <= y < H - 2:
                img[y:y + s, x:x + s] = MINT if rng.random() < .4 else TEAL


def flames(img: np.ndarray, x0: float, y0: float, t: float) -> None:
    """Spirit fire bursting out of the crack in the ground, t ticks after the hit."""
    if t > 22:
        return
    rise = min(1., (t + 1.5) / 4) * max(0., 1 - max(0., t - 7) / 15) ** .7
    for cx, high, wide in ((0, 78, 12), (-14, 40, 9), (15, 48, 10), (28, 24, 8), (-26, 20, 7)):
        tall = high * rise * (.8 + .35 * noise(np.array([t * .5 + cx]), np.array([1.]), 4)[0])
        if tall < 2:
            continue
        up = (y0 + abs(cx) * .06 - YY) / tall
        sway = (noise(YY / 13 + t * .55, XX * 0 + cx, 21) - .5) * 12 * np.clip(up, 0, 1)
        half = wide * (1 - np.clip(up, 0, 1)) ** .75 * (.55 + .6 * noise(YY / 7 + t * .8, XX * 0 + cx + 5, 22)) * (1 if t < 9 else 1 - (t - 9) / 18)
        d = abs(XX - x0 - cx - sway) / np.maximum(half, .01)
        ash = noise(XX / 4, YY / 5 + t * .6, 23)
        alive = (up >= 0) & (up <= 1) & (d <= 1) & (ash > (t - 6) / 16)
        heat = 1.25 - d * .8 - up * .55 - t * .04
        for low, color in ((-9, DARK), (.12, DEEP), (.3, TEAL), (.5, MINT), (.75, WHITE)):
            paint(img, alive & (heat >= low), color)


def ring(img: np.ndarray, x0: float, y0: float, t: float) -> None:
    if t > 12:
        return
    r = 10 + 52 * (1 - math.exp(-t / 4.5))
    e = np.hypot(XX - x0, (YY - y0) / .36)
    thick = max(1.5, 7 - t * .55)
    alive = (e < r) & (e > r - thick * 1.6) & (noise(XX / 5, YY / 3, 31) > (t - 4) / 9)
    paint(img, alive, TEAL if t > 6 else MINT)
    paint(img, alive & (e > r - thick * .7), MINT if t > 6 else WHITE)


def dust(img: np.ndarray, x0: float, y0: float, t: float) -> None:
    """Clouds thrown out along the floor: fast at first, then the air holds them; they thin out from the edges."""
    if t > 40:
        return
    rng = np.random.default_rng(9)
    puffs = []
    for i in range(20):
        side = -1 if i % 2 else 1
        speed, size, depth = rng.uniform(1.8, 6.4), rng.uniform(3.5, 7.5), rng.uniform(-6, 8)
        reach = speed * 7 * (1 - math.exp(-t / 7))
        grow = size * min(1., .45 + t / 7) * max(0., 1 - max(0., t - 12) / 28)
        puffs.append((depth, x0 + side * reach, y0 + depth - t * rng.uniform(.05, .28) - grow * .4, grow, i))
    for depth, x, y, r, i in sorted(puffs):
        if r < 1:
            continue
        d = np.hypot(XX - x, (YY - y) * 1.15) + (noise(XX / 3 + i, YY / 3, 41) - .5) * 3
        ash = noise(XX / 3.2 + i * 7, YY / 3.2 + t * .1, 42) > (t - 14) / 26
        body = (d < r) & ash
        paint(img, body, DUST[1])
        paint(img, body & (YY - y > r * .25), DUST[2])
        paint(img, body & (np.hypot(XX - x + r * .25, YY - y + r * .35) < r * .5), DUST[0])


def debris(img: np.ndarray, x0: float, y0: float, t: float) -> None:
    """Stones: thrown up, pulled down (0.34 px per tick per tick), one low bounce, then they lie still."""
    rng = np.random.default_rng(17)
    for i in range(15):
        vx, vy, s, ground = rng.uniform(-3.1, 3.1), -rng.uniform(3.2, 7.2), int(rng.integers(1, 4)), y0 + rng.uniform(-5, 9)
        land = (-vy + math.sqrt(vy * vy + 2 * .34 * (ground - y0 + 6))) / .34
        if t <= land:
            x, y = x0 + vx * t, y0 - 6 + vy * t + .17 * t * t
        else:
            b, v2 = t - land, vy * .3
            hop = -2 * v2 / .34
            x = x0 + vx * land + vx * .35 * min(b, hop)
            y = ground + (v2 * b + .17 * b * b if b < hop else 0)
        if t > 34 + i:
            continue
        x, y = int(x), int(y)
        if 0 <= x < W - 4 and 3 <= y < H - 4:
            img[y - 1:y + s + 1, x - 1:x + s + 1] = INK
            img[y:y + s, x:x + s] = DUST[1]
            img[y, x:x + s] = DUST[0]


def sparks(img: np.ndarray, x0: float, y0: float, t: float) -> None:
    rng = np.random.default_rng(23)
    for i in range(34):
        a, v, life = rng.uniform(-math.pi * .97, -math.pi * .03), rng.uniform(3., 8.5), rng.uniform(12, 40)
        if t > life:
            continue
        slow = 9.
        vx, vy = v * math.cos(a), v * math.sin(a)

        def at(q):
            f = slow * (1 - math.exp(-q / slow))
            return x0 + vx * f, y0 - 4 + vy * f + .06 * q * q
        x, y = at(t)
        if y > y0 + 8:
            continue
        px, py = at(max(0., t - 1.6))
        n = max(1, int(max(abs(x - px), abs(y - py))))
        for j in range(n + 1):
            cx, cy = round(px + (x - px) * j / n), round(py + (y - py) * j / n)
            if 0 <= cx < W and 0 <= cy < H:
                img[cy, cx] = (WHITE if t < 8 else MINT) if j > n * .5 else TEAL if t < life * .7 else DEEP


def gather(img: np.ndarray, to: tuple, t: float) -> None:
    """Before the leap: motes are drawn into the blade, faster the closer they get."""
    rng = np.random.default_rng(29)
    for i in range(16):
        start, a, r = rng.uniform(0, 9), rng.uniform(0, math.tau), rng.uniform(16, 34)
        k = (t - start) / 9
        if 0 <= k <= 1:
            q = r * (1 - k * k)
            x, y = int(to[0] + q * math.cos(a + k)), int(to[1] + q * math.sin(a + k) * .8)
            if 0 <= x < W - 1 and 0 <= y < H - 1:
                img[y, x] = WHITE if k > .6 else MINT
                img[y, x + 1] = TEAL


# --- the clip: (first tick, pose, shift x, y, pull on hair and coat x, y, blade heat)
KEYS = [
    (0, "p5_recover", 0, 0, 0, 0, 0), (2, "p5_recover", -2, 1, 2, -1, 0),
    (4, "p1_windup", 2, 0, 5, 2, 0), (7, "p1_windup", 0, 0, 2, -2, 0), (10, "p1_windup", -1, 1, -1, 1, 0),
    (13, "p1_windup", -2, 1, -2, 2, .5), (16, "p1_windup", 0, 0, -3, 1, 1),
    (18, "p2_leap", -6, 4, 2, -3, 1), (20, "p2_leap", 0, -3, 0, 0, 1), (22, "p2_leap", 4, -4, -1, 3, 1),
    (23, "p3_strike", -2, -2, -2, 0, 1),
    (25, "p4_impact", 0, 0, 0, -2, 1), (28, "p4_impact", 1, 1, 1, -4, 0), (31, "p4_impact", 1, 1, 3, 1, 0),
    (34, "p4_impact", 0, 1, 4, 5, 0), (38, "p4_impact", 0, 0, 3, 4, 0), (42, "p4_impact", -1, 0, 2, 5, 0),
    (44, "p5_recover", 6, 1, -4, 2, 0), (47, "p5_recover", 3, 0, 2, -2, 0), (49, "p5_recover", 1, 0, -1, 1, 0), (51, "p5_recover", 0, 0, 0, 0, 0),
]
GROUND = (178, FLOOR + 5)                   # where the blade lands


def frame(t: int) -> np.ndarray:
    """The whole picture at tick t; the light outlasts the clip."""
    key = [k for k in KEYS if k[0] <= max(t, 0)][-1]
    if t < 0 or t >= 51:                     # in her stance: breath and wind
        a = t * math.tau / 48
        key = (0, "p5_recover", 0, 0, 2.5 * math.sin(a), 2 * math.cos(a), 0)
    img = np.zeros((H, W, 4), np.uint8)
    s = t - HIT
    if s >= 0:
        ring(img, *GROUND, s)
    back = np.zeros_like(img)
    if 18 <= t < 23:
        arc(back, (122, 74), 60, -150, -138 + (t - 17) * 17, 13, t, 0)
    if t in (23, 24):
        arc(back, (126, 88), 66, -168, 30, 29, t, 0)
    if s >= 0 and s < 16:
        arc(back, (130, 88), 65 + s * .3, -165 + s * 2, 38, 27, t, max(0., (s - 1) / 14))
    over_body = 23 <= t < 27
    if not over_body:
        img[back[..., 3] > 0] = back[back[..., 3] > 0]
    who = figure(key[1], key[2], key[3], (key[4], key[5]), key[6], lit=0 <= s < 3)
    img[who[..., 3] > 0] = who[who[..., 3] > 0]
    if over_body:
        img[back[..., 3] > 0] = back[back[..., 3] > 0]
        edge = who[..., 3] > 0                                 # she stays readable inside the light
        img[edge & (XX < 176)] = who[edge & (XX < 176)]
    if 5 <= t < 19:
        gather(img, (82, 50), t - 5)
    if s >= 0:
        flames(img, *GROUND, s)
        if s > 1:
            dust(img, *GROUND, s)
            debris(img, *GROUND, s)
        sparks(img, *GROUND, s)
    return img


def shake(s: int) -> tuple:
    if not 0 <= s < 14:
        return 0, 0
    q = 4 * (1 - s / 14) ** 2
    return round(q * math.sin(s * 2.4)), round(q * math.cos(s * 3.1))


def main() -> None:
    path = next(a.split("=", 1)[1] for a in sys.argv if a.startswith("--gif="))
    old = "--old" in sys.argv
    small = ROOT / "game/assets/characters/seris/pixel/seris_64"
    was = json.loads((small / "sheet.json").read_text())["facings"]["front_right"] if old else {}
    pics, times = [], []
    ticks = list(range(-24, 88, 2))
    for t in ticks:
        t = HIT if t == 26 else t
        holds = 3 if t == HIT else 1                            # the pause on the hit
        for h in range(holds):
            img = Image.new("RGBA", (W + (176 if old else 0), H), (43, 46, 62, 255))
            ImageDraw.Draw(img).rectangle((0, FLOOR - 14, img.width, H), fill=(52, 55, 74, 255))
            ox, oy = shake(t - HIT + h * 2) if t >= HIT else (0, 0)
            img.alpha_composite(Image.fromarray(np.roll(frame(t), (oy, ox), (0, 1))), (img.width - W, 0))
            if old:
                clip = was["heavy_attack"] if 0 <= t < 51 else was["idle"][:1]
                name = clip[t if 0 <= t < 51 else 0]
                img.alpha_composite(Image.open(small / "body" / name), (56, FLOOR - 62))
                img.alpha_composite(Image.open(small / "weapon" / name), (0, FLOOR - 94))
            big = img.resize((img.width * 3, H * 3), Image.NEAREST)
            if old:
                font = ImageFont.load_default(22)
                ImageDraw.Draw(big).text((14, 8), "antes", fill="white", font=font)
                ImageDraw.Draw(big).text((176 * 3 + 14, 8), "agora", fill="white", font=font)
            pics.append(big.convert("RGB").quantize(80, dither=Image.Dither.NONE))
            times.append(30 if t % 6 else 40)                   # GIFs count in hundredths: 33 ms on average
    pics[0].save(path, save_all=True, append_images=pics[1:], duration=times, loop=0)


if __name__ == "__main__":
    main()
