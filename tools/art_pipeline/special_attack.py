"""Last Rite, front-right: seven bells toll, seven cuts silence them. Drawn poses (seris_64_src/heavy) with the same
scythe, drag, fire, dust and falling stones as heavy_attack.py, plus impact frames: for a few ticks the picture drops
to two flat tones. Those of the bell cuts stay in the drawing; the two of the last cut take the whole screen, so the
sheet lists them ("impact") and the game (or the GIF here) paints everything around her.

    python tools/art_pipeline/special_attack.py --gif=/tmp/special.gif
"""
import math
import sys

import numpy as np
from PIL import Image, ImageDraw

import heavy_attack as base
from animate_set import DEEP, GOLD, INK, MINT, ROOT, TEAL
from heavy_attack import DARK, FLOOR, H, LIGHT_ALPHA, POSES, W, WHITE, XX, YY, arc, dust, figure, flames, gather, noise, paint, shake

LENGTH, CHARGE, HIT = 120, 18, 77
CUTS = [43, 48, 53, 57, 61, 64]              # one bell each, closer and closer together; HIT takes the seventh
IMPACT = [(HIT, 3, 0), (HIT + 3, 3, 1)]      # whole-screen impact frames: first tick, ticks, 0 white or 1 dark ground

POSES.update({
    "special1": dict(x=75, base=73, fists=[(33, 36), (33, 41)], axis=(0., -1.), reach=36, butt=31, front=True,
                     loose=[(0, 24, 15, 45, 20, 28), (0, 44, 23, 67, 28, 42)]),
    "special2": dict(x=66, base=68, fists=[(53, 3), (22, 3)], axis=(1., 0.), reach=32, butt=20, front=True,
                     loose=[(0, 5, 21, 38, 32, 24), (51, 6, 70, 34, 46, 24), (9, 35, 30, 56, 38, 36), (51, 32, 68, 59, 46, 36)]),
    "special3": dict(x=60, base=47, fists=[(63, 23), (54, 23)], axis=(1., 0.), reach=33, butt=14,
                     loose=[(9, 9, 32, 23, 38, 14), (4, 26, 30, 38, 35, 30)]),
    "special4": dict(x=66, base=58, fists=[(16, 23), (22, 23)], axis=(-1., 0.), reach=33, butt=14, flip=True, front=True,
                     loose=[(54, 7, 73, 23, 48, 14), (52, 25, 77, 48, 44, 32)]),
    "special5": dict(x=72, base=61, fists=[(25, 24), (25, 24)], axis=(-.72, -.69), reach=34, butt=11,
                     loose=[(56, 26, 74, 41, 50, 30), (57, 37, 76, 54, 50, 42)]),
})

# (first tick, pose, shift x, y, pull on hair and coat x, y, blade heat)
KEYS = [
    (0, "special1", 0, 2, 3, 3, 0), (2, "special1", 0, 0, 0, 0, 0), (6, "special1", 0, 0, -1, -2, 0), (10, "special1", 0, 0, 1, -3, 0),
    (14, "special1", 0, 0, -1, -4, .5), (18, "special1", 0, 0, 1, -5, .5), (22, "special1", 0, 0, -1, -6, 1), (25, "special1", 0, 2, 0, 3, 1),
    (27, "special2", 0, -4, 0, 5, 1), (28, "special2", 0, -10, 0, 4, 1), (30, "special2", 0, -15, 0, 1, 1), (32, "special2", 0, -18, 0, -2, 1),
    (35, "special2", 0, -19, 0, -4, 1), (38, "special2", 0, -20, 0, -5, 1), (42, "special3", 0, -8, 0, -5, 1),
    (43, "special3", 0, 0, -3, 0, 1), (46, "special3", 1, 1, 2, 2, 1), (48, "special4", 0, 0, 3, -1, 1), (51, "special4", 0, 1, -2, 2, 1),
    (53, "special3", 0, 0, -3, -1, 1), (55, "special3", 1, 1, 1, 1, 1), (57, "special4", 0, 0, 3, -1, 1), (59, "special4", 0, 1, -1, 1, 1),
    (61, "special3", 0, 0, -4, -1, 1), (64, "special4", 0, 0, 4, -1, 1), (66, "special4", 0, 1, 2, 1, 1),
    (67, "q2_coil", 6, 1, 6, 2, .5), (69, "q2_coil", 3, 1, 2, -1, .5), (71, "q2_coil", 0, 2, -2, 2, 1), (74, "q2_coil", -1, 3, -3, 3, 1),
    (76, "special4", 4, 0, 5, -2, 1), (77, "special3", 8, 0, -5, -1, 1), (80, "special5", 8, 0, 5, -4, 1),
    (83, "special5", 9, 0, 4, -2, 1), (86, "special5", 9, 1, 2, 2, .5), (89, "special5", 8, 1, -2, 1, 0), (93, "special5", 8, 1, 1, -1, 0),
    (98, "special5", 8, 1, 0, 1, 0), (103, "p5_recover", 5, 1, -3, 2, 0), (106, "p5_recover", 1, 0, 2, -1, 0), (110, "q1_stance", 0, 1, -3, 3, 0),
    (113, "q1_stance", 0, 0, 2, -1, 0), (116, "q1b_stance_high", 0, 1, -1, 1, 0),
]
MID = (104, FLOOR - 4)                       # the rite's centre on the ground
RX, RY = 84, 21


def bell_at(i: int, t: float) -> tuple:
    """Bell i hangs over the circle; they turn while she rises and stand still for the cuts."""
    turn = 200 * (1 - (1 - np.clip((t - 24) / 17, 0, 1)) ** 2)
    a = math.radians(12 - i * 360 / 7 - 200 + turn)
    lift = 34 + 3 * math.sin(t * .16 + i * 1.9)
    return MID[0] + RX * math.cos(a), MID[1] + RY * math.sin(a), lift, math.sin(a)


# Struck so that each half turn takes one from the side the blade sweeps: behind, before, behind...; 0 is the last.
BACK = sorted(range(1, 7), key=lambda i: bell_at(i, 60)[3])
ORDER = [BACK[0], BACK[5], BACK[1], BACK[4], BACK[2], BACK[3], 0]
STRUCK = dict(zip(ORDER, CUTS + [HIT]))
BELL = ["...##...", "..#gg#..", ".#gwgg#.", ".#gwgd#.", ".#gwgd#.", "#ggggdd#", "#gddddd#", ".##ww##."]
INKS = {"#": INK, "g": GOLD, "w": (0xff, 0xf0, 0xc0, 255), "d": (0xa8, 0x5a, 0x24, 255)}


def stamp(img: np.ndarray, x: float, y: float, rows: list, lean: float = 0., cols: tuple = (0, 8), glow: bool = False) -> None:
    for j, row in enumerate(rows):
        for i in range(*cols):
            if row[i] != ".":
                px, py = round(x + i - 4 + lean * j / 4), round(y + j)
                if 0 <= px < W and 0 <= py < H:
                    img[py, px] = WHITE if glow and row[i] != "#" else TEAL if glow else INKS[row[i]]


def star(img: np.ndarray, x: float, y: float, r: float, spikes: int, seed: int, color: tuple) -> None:
    a, d = np.arctan2(YY - y, XX - x), np.hypot(XX - x, YY - y)
    k = (a / math.tau * spikes + seed * .37) % 1
    n = np.floor(a / math.tau * spikes + seed * .37)
    long = .55 + .45 * noise(n, n * 0, seed)
    paint(img, d < r * long * (1 - 2 * abs(k - .5)) ** 1.6 + r * .16, color)


def bells(img: np.ndarray, t: int, near: bool) -> None:
    for i in range(7):
        x, y, lift, depth = bell_at(i, min(t, STRUCK[i]))
        if (depth > 0) != near:
            continue
        born = 3 + 3 * i
        if t < born:
            continue
        s = t - STRUCK[i]
        top = y - lift
        if s < 0:
            age = t - born
            swing = 5 * math.exp(-age / 9) * math.sin(age * .75)       # tolls when it appears, then settles
            if age < 6:
                e = np.hypot(XX - x, YY - top - 4)
                paint(img, abs(e - 4 - age * 2.4) < 1.1 - age * .1, MINT)
            stamp(img, x, top, BELL, swing, glow=age < 2)
            if age > 1:
                img[int(top) - 5:int(top), int(x)] = TEAL             # the thread of light it hangs from
        elif s < 26:                                                    # cut in two: the halves fall and spin away
            for side, cols in ((-1, (0, 4)), (1, (4, 8))):
                px, py = x + side * (2 + s * 1.5), top - s * 2.2 + .25 * s * s
                if py < y + 2:
                    stamp(img, px, py, BELL, side * min(3, s * .5), cols, glow=s < 2)


def circle(img: np.ndarray, t: int) -> None:
    """The circle on the ground: a thin line that closes as the bells come, a mark under each bell."""
    if t < 2 or t >= HIT:
        return
    a = (np.degrees(np.arctan2((YY - MID[1]) / RY, (XX - MID[0]) / RX)) + 90) % 360
    e = np.hypot((XX - MID[0]) / RX, (YY - MID[1]) / RY)
    line = abs(e - 1) * RX * np.hypot(np.cos(np.radians(a - 90)), RY / RX * np.sin(np.radians(a - 90))) < .8
    paint(img, line & (a < min(360, (t - 2) * 17)), TEAL)
    paint(img, line & (a < min(360, (t - 2) * 17)) & (noise(a / 11 - t * .7, a * 0, 61) > .62), MINT)
    for i in range(7):
        if 3 + 3 * i <= t < STRUCK[i]:
            x, y, _, _ = bell_at(i, t)
            paint(img, np.hypot(XX - x, (YY - y) * 2.6) < 5, DEEP)
            paint(img, np.hypot(XX - x, (YY - y) * 2.6) < 3, MINT)


def updraught(img: np.ndarray, t: int) -> None:
    """Light rising around her while she gathers it: streaks, faster as it goes."""
    rng = np.random.default_rng(71)
    power = np.clip((t - 8) / 22, 0, 1)
    for i in range(46):
        x, speed, size, phase = MID[0] + rng.normal(0, 26), rng.uniform(2.2, 5.5), rng.integers(4, 15), rng.uniform(0, 110)
        if rng.random() > power:
            continue
        y = MID[1] + 4 - (t * speed + phase) % 112
        for j in range(int(size * (.4 + power))):
            if 0 <= int(y) + j < MID[1] + 4 and 0 <= int(x) < W:
                img[int(y) + j, int(x)] = WHITE if j < 2 else MINT if j < size * .5 else TEAL


def pillars(img: np.ndarray, t: float, near: bool) -> None:
    """After the last cut: spirit fire where each bell hung, one after another around the circle."""
    for n, i in enumerate(ORDER[::-1]):
        x, y, _, depth = bell_at(i, HIT)
        s = t - 4 - n * 1.5
        if s >= 0 and (depth > 0) == near:
            flames(img, x, y + 2, s * .8, 1.25 if n == 0 else .5 if depth > 0 else .95)


def shock(img: np.ndarray, t: float) -> None:
    r = 20 + 92 * (1 - math.exp(-t / 5))
    e = np.hypot(XX - MID[0], (YY - MID[1]) / .27)
    ash = noise(XX / 6, YY / 3, 31) > (t - 5) / 12
    paint(img, (e < r) & (e > r - max(3, 20 - t)) & ash, TEAL)
    paint(img, (e < r) & (e > r - max(2, 11 - t * .7)) & ash, MINT)
    paint(img, (e < r) & (e > r - max(1, 5 - t * .5)) & ash, WHITE)


def stones(img: np.ndarray, t: float) -> None:
    """The floor breaks along the whole circle: stones up, then down at 0.5 px per tick per tick, one low bounce."""
    rng = np.random.default_rng(83)
    for i in range(26):
        a, v = rng.uniform(0, math.tau), rng.uniform(.4, 2.)
        x0, y0 = MID[0] + RX * .8 * math.cos(a), MID[1] + RY * .8 * math.sin(a)
        vx, vy, size, ground = v * math.cos(a), -rng.uniform(3, 7.5), int(rng.integers(1, 5)), min(y0 + 4, H - 8)
        land = 2 * -vy / .5
        if t > land + 12 + i % 7:
            continue
        b, v2 = max(0., t - land), vy * .28
        hop = -2 * v2 / .5
        q = min(t, land)
        x = x0 + vx * q + vx * .4 * min(b, hop)
        y = y0 + vy * q + .25 * q * q if t < land else ground + (v2 * b + .25 * b * b if b < hop else 0)
        x, y = int(x), int(y)
        if 1 <= x < W - 6 and 2 <= y < H - 6:
            img[y - 1:y + size + 1, x - 1:x + size + 1] = INK
            img[y:y + size, x:x + size] = base.DUST[1]
            img[y, x:x + size] = base.DUST[0]


def embers(img: np.ndarray, t: float) -> None:
    rng = np.random.default_rng(89)
    for i in range(60):
        a, r, up, life = rng.uniform(0, math.tau), rng.uniform(20, 95), rng.uniform(.5, 2.2), rng.uniform(14, 42)
        if t > life:
            continue
        x = MID[0] + (r + 14 * (1 - math.exp(-t / 6))) * math.cos(a) + 2.5 * math.sin(t * .3 + i)
        y = MID[1] + r * .25 * math.sin(a) - 22 * up * (1 - math.exp(-t / 12)) - t * up * .5
        if 0 <= x < W - 1 and 0 <= y < H:
            img[int(y), int(x):int(x) + (2 if t < life * .5 else 1)] = WHITE if t < life * .3 else MINT if t < life * .7 else TEAL


def two_tone(img: np.ndarray, dark: bool) -> np.ndarray:
    """An impact frame of a figure: an ink shape with only its brightest lights left, or a white one with its darks,
    and a clean edge around it so she reads at a glance."""
    out = np.zeros_like(img)
    solid = img[..., 3] > 0
    tone = img[..., :3].astype(int).sum(-1)
    grown = solid.copy()
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (-1, -1), (1, -1), (-1, 1), (0, 2), (0, -2), (2, 0), (-2, 0)):
        grown |= np.roll(solid, (dy, dx), (0, 1))
    out[grown] = INK if dark else WHITE
    out[solid] = WHITE if dark else INK
    out[solid & ((tone < 230) & (tone > 120) if dark else (tone > 510))] = INK if dark else WHITE
    return out


def burst(img: np.ndarray, x: float, y: float, seed: int, dark: bool, size: float = 1.) -> None:
    """The torn ground of an impact frame that stays in the drawing, with lines running at the hit."""
    a, d = np.arctan2((YY - y) * 1.5, XX - x), np.hypot(XX - x, (YY - y) * 1.5)
    n = noise(a * 5.1 + 40, a * 0, seed)
    edge = size * (52 + 46 * abs((a / math.tau * 23 + seed * .31) % 1 - .5) * 2 * n)
    paint(img, d < edge, INK if dark else WHITE)
    line = (noise(a * 13 + 90, a * 0, seed + 3) > .68) & (d > 40 + 22 * n) & (d < edge)
    paint(img, line, WHITE if dark else INK)


def frame(t: int) -> np.ndarray:
    if t < 0 or t >= LENGTH:
        return base.frame(-1 if t < 0 else (t - LENGTH) % 50 - 50)
    key = [k for k in KEYS if k[0] <= t][-1]
    img = np.zeros((H, W, 4), np.uint8)
    s = t - HIT
    whole = next((mode for at, n, mode in IMPACT if at <= t < at + n), None)
    cut = max((c for c in CUTS if c <= t), default=None)
    fresh = cut is not None and t - cut < 2 and t < 67
    lit = (38 <= t < 40) or (83 <= t < 85) or (cut is not None and t - cut == 2 and t < 67)
    who = figure(key[1], key[2], key[3], (key[4], key[5]), key[6], lit=lit)
    here = who[..., 3] > 0

    # behind her
    if whole is None:
        circle(img, t)
        if t < 44:
            updraught(img, t)
        if s >= 0:
            shock(img, s)
            pillars(img, s, False)
        if 40 <= t < 42:
            burst(img, 104, 70, 5, t == 41, 1.05)
        if fresh:
            n = CUTS.index(cut)
            x, y, lift, _ = bell_at(ORDER[n], cut)
            burst(img, (104 * 2 + x) / 3, 98, 11 + n, n % 2 == 1, .62 + .05 * n)
        bells(img, t, False)
    turn = np.zeros_like(img)
    front = False
    if cut is not None and t < 72:
        n, q = CUTS.index(cut), t - cut
        front = n % 2 == 1                    # to the left she cuts through the front, to the right behind her back
        a0 = -8 if front else 172
        arc(turn, (104, 100), 86, a0, a0 + (150 if q == 0 else 186), 24 + n, t, max(0., (q - 1) / 6), .3)
    if t == 76:
        arc(turn, (104, 98), 80, -20, 150, 20, t, 0, .34)
    if 0 <= s < 20:
        arc(turn, (106, 98), 100 + s * .3, 18 + s * 2, 372 + s * 2, 44, t, max(0., (s - 6) / 13), .4)
        half = YY > 98                         # the last cut goes all the way round: far half behind her, near half before
        img[(turn[..., 3] > 0) & ~half] = turn[(turn[..., 3] > 0) & ~half]
        turn[~half] = 0
        front = True
    if not front:
        img[turn[..., 3] > 0] = turn[turn[..., 3] > 0]

    if whole is not None:                      # only she and the cut; the ground is painted by the screen
        light = img[..., 3] > 0
        near = turn[..., 3] > 0
        img[light | near] = INK if whole == 0 else WHITE
        core = (light & (np.roll(light, 3, 0) & np.roll(light, -3, 0))) | (near & (np.roll(near, 3, 0) & np.roll(near, -3, 0)))
        img[core] = MINT if whole == 0 else TEAL
        who = two_tone(who, whole == 1)
        img[who[..., 3] > 0] = who[who[..., 3] > 0]
        x, y, lift, _ = bell_at(0, HIT)
        star(img, x, y - lift + 4, 34, 11, 3 + whole, INK if whole == 0 else WHITE)
        star(img, x, y - lift + 4, 20, 9, 5 + whole, WHITE if whole == 0 else INK)
        return img

    if fresh or 40 <= t < 42:
        who = two_tone(who, t == 41 or (fresh and CUTS.index(cut) % 2 == 1))
        here = who[..., 3] > 0
    img[here] = who[here]
    if front:
        hide = (turn[..., 3] > 0) & ~(here & (YY < 92))       # her face stays clear of the light
        img[hide] = turn[hide]
    if t < HIT:
        bells(img, t, True)
    if fresh:
        x, y, lift, _ = bell_at(ORDER[CUTS.index(cut)], cut)
        star(img, x, y - lift + 4, 22 - 5 * (t - cut), 9, cut, TEAL)
        star(img, x, y - lift + 4, 15 - 4 * (t - cut), 8, cut + 1, WHITE)
    if 66 <= t < 77:                           # silence: everything is drawn back into the blade
        p = POSES["q2_coil"]
        at = (p["x"] + p["fists"][0][0] + p["axis"][0] * p["reach"], FLOOR - p["base"] + p["fists"][0][1] + p["axis"][1] * p["reach"])
        gather(img, at, (t - 66) * 1.6)
    if s >= 6:
        bells(img, t, True)
        pillars(img, s, True)
        dust(img, MID[0], MID[1] + 6, s - 4)
        stones(img, s - 5)
        embers(img, s - 5)
    solid = here & (img == who).all(-1)
    img[(img[..., 3] > 0) & ~solid, 3] = LIGHT_ALPHA
    return img


def export(sheet: dict) -> None:
    """Write the clip into the game's set and tell it where the whole screen drops to two tones."""
    out = ROOT / "game/assets/characters/seris/pixel/seris_64/drawn"
    steps = sorted({k[0] for k in KEYS} | set(range(0, LENGTH, 2)) | set(CUTS) | {c + 1 for c in CUTS} | {c + 2 for c in CUTS} | {40, 41, 42, HIT + 1, HIT + 3, HIT + 6, HIT + 7})
    clip = []
    for t in range(LENGTH):
        step = [q for q in steps if q <= t][-1]
        name = "front_right_special_%d.png" % step
        if step == t:
            Image.fromarray(frame(t)).save(out / name)
        clip.append("drawn/" + name)
    sheet["facings"]["front_right"]["special"] = clip
    sheet.setdefault("impact", {}).setdefault("front_right", {})["special"] = [list(i) for i in IMPACT]


def screen(size: tuple, at: tuple, dark: bool, seed: int) -> Image.Image:
    """What the game's impact shader does to everything around her, for the GIF."""
    yy, xx = np.mgrid[0:size[1], 0:size[0]].astype(float)
    a, d = np.arctan2(yy - at[1], xx - at[0]), np.hypot(xx - at[0], yy - at[1])
    n = noise(a * 26 + 200, a * 0, seed)
    line = (n > .62) & (d > 46 + 60 * noise(a * 26 + 200, a * 0, seed + 1))
    img = np.zeros((size[1], size[0], 4), np.uint8)
    img[:] = INK if dark else WHITE
    img[line] = WHITE if dark else INK
    return Image.fromarray(img)


def main() -> None:
    path = next(a.split("=", 1)[1] for a in sys.argv if a.startswith("--gif="))
    pics, times = [], []
    for t in list(range(-20, 0, 5)) + list(range(0, LENGTH)) + list(range(LENGTH, LENGTH + 40, 5)):
        if 0 <= t < LENGTH and t % 2 and not (t in CUTS or t - 1 in CUTS or t in (41, HIT, HIT + 3, HIT + 6)):
            continue
        img = Image.new("RGBA", (W, H), (43, 46, 62, 255))
        ImageDraw.Draw(img).rectangle((0, FLOOR - 30, W, H), fill=(52, 55, 74, 255))
        whole = next((mode for at, n, mode in IMPACT if at <= t < at + n), None)
        if whole is not None:
            img = screen((W, H), (150, 88), whole == 1, 7 + whole)
        else:
            pic = shadow_of(frame(t))
            img.alpha_composite(Image.fromarray(pic))
        s = t - HIT - 6
        ox, oy = shake(s) if s >= 0 else (0, 0)
        for c in CUTS:
            if 0 <= t - c < 4:
                ox, oy = ((-2, 1), (2, -1), (-1, 0), (0, 0))[t - c]
        pic = frame(t).copy()
        pic[..., 3] = np.where(pic[..., 3] > 0, 255, 0)
        img.alpha_composite(Image.fromarray(np.roll(pic, (oy, ox), (0, 1))))
        pics.append(img.resize((W * 4, H * 4), Image.NEAREST).convert("RGB").quantize(80, dither=Image.Dither.NONE))
        times.append(t)
    waits = [max(20, round((b - a) * 100 / 60) * 10) for a, b in zip(times, times[1:] + [times[-1] + 5])]
    pics[0].save(path, save_all=True, append_images=pics[1:], duration=waits, loop=0)


def shadow_of(who: np.ndarray) -> np.ndarray:
    """Her shadow on the floor of the GIF, from the figure alone: light casts none."""
    solid = who[..., 3] == 255
    out = np.zeros((H, W, 4), np.uint8)
    for y, x in np.argwhere(solid):
        up = FLOOR - y
        sx, sy = round(x + up * .3), round(FLOOR - 1 + up * .22)
        if 0 <= sx < W and 0 <= sy < H and up >= 0:
            out[sy, sx] = (0, 0, 0, 120)
    return out


if __name__ == "__main__":
    main()
