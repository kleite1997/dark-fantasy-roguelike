"""Seris gives in to the dark: the lantern dies, the shadow climbs her from the boots, seven bells of silence, and the
other her stands there. Same poses, scythe, drag, stones and impact frames as the other moves; the dark form is one
drawing so far (seris_64_src/heavy/dark_a.png), alive through drag and fire.

    python tools/art_pipeline/transform.py --gif=/tmp/transform.gif
"""
import math
import sys

import numpy as np
from PIL import Image, ImageDraw

import heavy_attack as base
import moves
import special_attack as rite
from animate_set import DEEP, INK, MINT, ROOT, TEAL
from heavy_attack import DARK, FLOOR, H, LIGHT_ALPHA, POSES, W, WHITE, XX, YY, dust, figure, flames, noise, paint, shake
from special_attack import MID, burst, star, two_tone

HIT, LENGTH = 66, 118
IMPACT = [(HIT, 3, 0), (HIT + 3, 4, 1)]
BEATS = [16, 28, 37]                         # her heart; closer together
NIGHT = [(0x14, 0x10, 0x16, 255), (0x2a, 0x24, 0x2e, 255), (0x46, 0x3c, 0x4c, 255)]


def night_steel(arm: np.ndarray) -> np.ndarray:
    tone, on = arm[..., :3].astype(int).sum(-1), arm[..., 3] > 0
    out = arm.copy()
    for low, color in ((0, NIGHT[0]), (150, NIGHT[1]), (330, TEAL), (560, WHITE)):
        out[on & (tone >= low)] = color
    return out


POSES["dark_a"] = moves.pose(52, 72, (75, 45), (36, 52), (.986, -.166), 27, 14,
                             [(0, 10, 34, 36, 44, 24), (0, 36, 30, 72, 42, 46)], look=night_steel)
KEYS = [
    (0, "q1_stance", 0, 0, 0, 0), (4, "p5_recover", 4, 1, 3, 2), (7, "special1", 6, 1, 3, 2), (10, "special1", 6, 0, -1, -1), (16, "special1", 6, 1, 1, 3),
    (19, "special1", 6, 0, -1, -2), (23, "hurt2", 4, 0, 4, -2), (26, "hurt2", 4, 1, 0, 2), (28, "hurt2", 4, 3, 0, 4), (31, "hurt2", 4, 1, 0, -2),
    (37, "hurt2", 4, 3, 0, 4), (40, "hurt2", 4, 2, 0, 1), (43, "special2", 0, -2, 0, 6), (45, "special2", 0, -9, 0, 4), (48, "special2", 0, -13, 0, 1),
    (52, "special2", 0, -15, 0, -3), (57, "special2", 0, -16, 0, -5), (62, "special2", 0, -15, 0, 2), (HIT, "special2", 0, -14, 0, -6),
    (HIT + 3, "dark_a", 0, 0, 0, -5), (HIT + 9, "dark_a", 0, 1, -3, -5), (HIT + 13, "dark_a", 0, 1, 2, 3), (HIT + 17, "dark_a", 0, 0, -2, -2),
]
WIND = [(0, 0), (-2, -2), (-1, 2), (1, 3), (0, -1), (-2, -3), (-1, 1), (1, 2)]


def climb(who: np.ndarray, level: float, t: int) -> np.ndarray:
    """Night rising over her from the boots, its edge torn, with light in the cracks."""
    out = who.copy()
    on = who[..., 3] > 0
    if not on.any() or level <= 0:
        return out
    top = np.nonzero(on.any(1))[0].min()
    high = (FLOOR - YY) / max(1, FLOOR - top)
    dark = on & (high + (noise(XX / 5, YY / 5 - t * .12, 91) - .5) * .45 < level)
    tone = who[..., :3].astype(int).sum(-1)
    for low, color in ((0, NIGHT[0]), (260, NIGHT[1]), (480, NIGHT[2])):
        out[dark & (tone >= low)] = color
    vein = abs(noise(XX / 6 + 3, YY / 8, 92) - .5) < .028 + .02 * math.sin(t * .5)
    out[dark & vein] = MINT if t % 6 < 3 else TEAL
    front = dark & ~np.roll(dark, 1, 0) & np.roll(on, 1, 0)
    out[front] = TEAL
    return out


def black_fire(img: np.ndarray, x: float, y: float, t: float, size: float) -> None:
    """The same fire with its light turned inside out: a black heart and a thin burning edge."""
    tmp = np.zeros_like(img)
    flames(tmp, x, y, t, size)
    for was, now in ((WHITE, NIGHT[0]), (MINT, NIGHT[0]), (TEAL, NIGHT[1]), (DEEP, TEAL), (DARK, DEEP)):
        img[(tmp == was).all(-1)] = now


def pool(img: np.ndarray, t: float, reach: float) -> None:
    """Shadow spreading over the floor, with tongues that reach for her."""
    a = np.arctan2((YY - MID[1]) / .3, XX - MID[0])
    e = np.hypot(XX - MID[0], (YY - MID[1]) / .3)
    edge = reach * (.72 + .5 * noise(a * 3 + 20, a * 0 + t * .07, 95))
    paint(img, (e < edge) & (YY < H - 2), NIGHT[0])
    paint(img, (e < edge) & (e > edge - 2.2) & (YY < H - 2), DEEP)


def tongues(img: np.ndarray, t: float, power: float) -> None:
    """Black fire licking up out of the pool, each tongue in its own time."""
    for i, (x, y, size) in enumerate(((66, 3, .5), (146, 4, .55), (84, -6, .75), (126, -7, .8), (104, -9, .95))):
        black_fire(img, x, MID[1] + y, 4 + 2.5 * math.sin(t * .3 + i * 1.7) + .5 * math.sin(t * .9 + i), size * power)


def rim(img: np.ndarray, who: np.ndarray, color: tuple) -> None:
    on = who[..., 3] > 0
    paint(img, (np.roll(on, 1, 0) | np.roll(on, -1, 0) | np.roll(on, 1, 1) | np.roll(on, -1, 1)) & ~on, color)


def alive(who: np.ndarray, t: int) -> np.ndarray:
    """The fire in her hair, coat and eyes flickers."""
    out = who.copy()
    fire = (who[..., 3] > 0) & (who[..., 1].astype(int) - who[..., 0] > 60)
    hot = noise(XX / 4 + t * .35, YY / 4 + t * .1, 98)
    out[fire] = TEAL
    out[fire & (hot > .42)] = MINT
    out[fire & (hot > .62)] = WHITE
    return out


def tips(img: np.ndarray, who: np.ndarray, t: int) -> None:
    """Embers leave the burning ends and rise."""
    ends = np.argwhere((who[..., 3] > 0) & (who[..., 1].astype(int) - who[..., 0] > 60) & (XX < 86))
    if not len(ends):
        return
    rng = np.random.default_rng(99)
    for i in range(16):
        y, x = ends[rng.integers(len(ends))]
        age = (t + rng.integers(0, 24)) % 24
        px, py = int(x - age * .9 + math.sin(age * .5 + i) * 1.5), int(y - age * 1.1)
        if 0 <= px < W and 0 <= py < H:
            img[py, px] = WHITE if age < 5 else MINT if age < 13 else TEAL


def frame(t: int) -> np.ndarray:
    if t < 0:
        return base.frame(t)
    s = t - HIT
    if t >= LENGTH - 24:
        n = (t - LENGTH + 24) // 6
        wx, wy = WIND[n % len(WIND)]
        key = (0, "dark_a", 0, 1 if n % 8 in (2, 3, 4, 5) else 0, wx, wy)
    else:
        key = [k for k in KEYS if k[0] <= t][-1]
    who = figure(key[1], key[2], key[3], (key[4], key[5]))
    whole = next((mode for at, n, mode in IMPACT if at <= t < at + n), None)
    img = np.zeros((H, W, 4), np.uint8)
    if whole is not None:
        who = two_tone(who, whole == 1)
        img[who[..., 3] > 0] = who[who[..., 3] > 0]
        return img
    beat = next((b for b in BEATS if 0 <= t - b < 7), None)
    if s < 0:
        level = np.clip((t - 14) / 30, 0, 1.3)
        if 8 <= t < 14 and t % 3 or t >= 14:             # the lantern stutters, then it is out
            lamp = (who[..., 3] > 0) & (who[..., 1].astype(int) - who[..., 0] > 20) & (who[..., 1] > 90)
            who[lamp] = NIGHT[2]
        who = climb(who, level, t)
        pool(img, t, 74 * np.clip((t - 10) / 34, 0, 1) * (1 if t < 58 else 1 - (t - 58) / 9))
        if t >= 20:
            tongues(img, t, np.clip((t - 20) / 24, 0, 1) * (1 if t < 58 else 1 - (t - 58) / 8))
        if beat is not None:
            q = t - beat
            e = np.hypot(XX - 104, YY - 92)
            paint(img, abs(e - 16 - q * 9) < 3.2 - q * .4, TEAL if q < 3 else DEEP)
            if q < 2:
                burst(img, 104, 92, 103 + beat, True, .55 + .12 * BEATS.index(beat))
                who = two_tone(who, True)
        if t >= 54:
            base.gather(img, (104, 74), (t - 54) * .9)
        if t >= 40:                                       # by now she is night, and night burns at its edge
            rim(img, who, TEAL if t % 8 < 4 else MINT)
        img[who[..., 3] > 0] = who[who[..., 3] > 0]
    else:
        rite.shock(img, s - 4)
        spots = [(104 + 84 * math.cos(a), MID[1] + 21 * math.sin(a), math.sin(a)) for a in (i * math.tau / 7 + .3 for i in range(7))]
        for n, (x, y, depth) in enumerate(spots):
            if depth <= 0:
                black_fire(img, x, y + 2, (s - 6 - n) * .75, 1.05)
        if s >= 7:
            black_fire(img, 104, MID[1] - 3, (s - 7) * .5, 1.55)
        who = alive(who, t)
        if s < 9:
            tone = who[..., :3].astype(int).sum(-1)
            who[(who[..., 3] > 0) & (tone > 90)] = MINT
            who[(who[..., 3] > 0) & (tone > 330)] = WHITE
        tips(img, who, t)
        img[who[..., 3] > 0] = who[who[..., 3] > 0]
        for n, (x, y, depth) in enumerate(spots):
            if depth > 0:
                black_fire(img, x, y + 4, (s - 6 - n) * .75, .55)
        dust(img, MID[0], MID[1] + 6, s - 6)
        if s >= 7:
            rite.stones(img, s - 7)
            rite.embers(img, s - 7)
    solid = (who[..., 3] > 0) & (img == who).all(-1)
    img[(img[..., 3] > 0) & ~solid, 3] = LIGHT_ALPHA
    return img


def dimness(t: int) -> float:
    """The light leaves the room as the shadow climbs, and comes back slowly after she lands."""
    return float(np.clip((t - 10) / 36, 0, 1) * (1 if t < HIT else max(0, 1 - (t - HIT) / 40)))


def export(sheet: dict) -> None:
    out = ROOT / "game/assets/characters/seris/pixel/seris_64/drawn"
    clips = sheet["facings"]["front_right"]
    clips["dark_shift"], clips["dark_idle"] = [], []
    for t in range(LENGTH):                  # one file per tick: the dark of the room is tied to the drawing
        Image.fromarray(frame(t)).save(out / ("front_right_dark_shift_%d.png" % t))
        clips["dark_shift"].append("drawn/front_right_dark_shift_%d.png" % t)
    for i in range(24):
        Image.fromarray(frame(LENGTH + i * 2)).save(out / ("front_right_dark_idle_%d.png" % i))
        clips["dark_idle"].append("drawn/front_right_dark_idle_%d.png" % i)
    sheet["fps"].update(dark_shift=60, dark_idle=30)
    sheet.setdefault("impact", {}).setdefault("front_right", {})["dark_shift"] = [list(i) for i in IMPACT]
    sheet["dim"] = {"front_right": {"dark_shift": [round(.55 * dimness(t), 3) for t in range(LENGTH)]}}


def main() -> None:
    path = next(a.split("=", 1)[1] for a in sys.argv if a.startswith("--gif="))
    pics, times = [], []
    ticks = list(range(-30, 0, 5)) + [t for t in range(LENGTH) if t % 2 == 0 or t in (HIT + 3, HIT + 7)] + list(range(LENGTH, LENGTH + 72, 3))
    for t in ticks:
        whole = next((mode for at, n, mode in IMPACT if at <= t < at + n), None)
        dim = dimness(t)
        sky, ground = [tuple(int(c * (1 - .62 * dim)) for c in rgb) + (255,) for rgb in ((43, 46, 62), (52, 55, 74))]
        img = Image.new("RGBA", (W, H), sky)
        ImageDraw.Draw(img).rectangle((0, FLOOR - 30, W, H), fill=ground)
        pic = frame(t)
        if whole is not None:
            img = rite.screen((W, H), (104, 78), whole == 1, 17 + whole)
        else:
            img.alpha_composite(Image.fromarray(rite.shadow_of(pic)))
        pic[..., 3] = np.where(pic[..., 3] > 0, 255, 0)
        ox, oy = shake(t - HIT - 7) if t >= HIT + 7 else (0, 0)
        for b in BEATS:
            if 0 <= t - b < 4:
                ox, oy = ((-2, 0), (2, 1), (-1, 0), (0, 0))[t - b]
        img.alpha_composite(Image.fromarray(np.roll(pic, (oy, ox), (0, 1))))
        pics.append(img.resize((W * 4, H * 4), Image.NEAREST).convert("RGB").quantize(80, dither=Image.Dither.NONE))
        times.append(t)
    waits = [max(20, round((b - a) * 100 / 60) * 10) for a, b in zip(times, times[1:] + [times[-1] + 3])]
    pics[0].save(path, save_all=True, append_images=pics[1:], duration=waits, loop=0)


if __name__ == "__main__":
    main()
