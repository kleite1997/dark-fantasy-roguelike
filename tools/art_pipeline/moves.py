"""The other front-right moves from drawn poses: run, light attack, dodge, hurt and form shift. Same scythe, drag,
light, dust and gravity as heavy_attack.py; two-tone impact pictures from special_attack.py.

    python tools/art_pipeline/moves.py --gif=/tmp/moves.gif [--clip=run]
"""
import math
import sys

import numpy as np
from PIL import Image, ImageDraw

import heavy_attack as base
import special_attack as rite
from animate_set import DEEP, GOLD, HAFT, INK, IVORY, MINT, ROOT, TEAL
from heavy_attack import DUST, FLOOR, H, LIGHT_ALPHA, POSES, W, WHITE, XX, YY, arc, figure, noise, paint
from special_attack import burst, star, two_tone

LENGTHS = {"attack": 22, "dodge": 12, "hurt": 24, "form_shift": 60}
RUN_FPS, RUN_SPEED = 32, 4.8                 # canvas pixels the ground moves back per run drawing


def pose(x: int, bottom: int, lead: tuple, back: tuple, axis: tuple, reach: int, butt: int, loose: list, **more) -> dict:
    n = math.hypot(*axis)
    return dict(x=x, base=bottom, fists=[lead, back], axis=(axis[0] / n, axis[1] / n), reach=reach, butt=butt, loose=loose, **more)


POSES.update({
    "run1": pose(56, 52, (33, 27), (33, 27), (-.99, -.13), 27, 9, [(20, 3, 45, 20, 50, 12), (16, 29, 42, 43, 46, 32)], flip=True),
    "run2": pose(56, 45, (27, 22), (27, 22), (-.99, .11), 27, 12, [(23, 4, 43, 17, 50, 10), (15, 25, 40, 35, 45, 28)], flip=True),
    "run3": pose(55, 57, (32, 27), (32, 27), (-.98, .15), 27, 12, [(23, 8, 46, 22, 52, 14), (18, 31, 42, 41, 46, 32)], flip=True),
    "run4": pose(60, 51, (25, 27), (25, 27), (-.99, .1), 27, 18, [(19, 4, 42, 20, 48, 12), (13, 31, 38, 40, 42, 30)], flip=True),
    "run5": pose(53, 50, (30, 31), (30, 31), (-.98, .16), 27, 9, [(28, 1, 48, 16, 54, 12), (15, 17, 36, 28, 40, 26)], flip=True),
    "run6": pose(61, 50, (28, 25), (28, 25), (-.98, .17), 27, 12, [(21, 7, 42, 22, 48, 14), (15, 28, 40, 38, 44, 30)], flip=True),
    "light1": pose(60, 56, (20, 32), (29, 32), (-1, 0), 25, 6, [(52, 11, 72, 25, 46, 16), (54, 29, 75, 46, 46, 34)], flip=True),
    "light2": pose(68, 56, (59, 31), (37, 28), (.99, .12), 23, 14, [(9, 7, 32, 23, 38, 12), (6, 28, 30, 44, 34, 32)]),
    "light3": pose(70, 57, (65, 16), (45, 24), (.93, -.36), 23, 14, [(50, 4, 72, 32, 44, 22), (56, 33, 72, 47, 50, 36)]),
    "dodge1": pose(68, 35, (29, 13), (29, 13), (-1, 0), 27, 6, [(20, 19, 36, 34, 40, 22)]),
    "dodge2": pose(66, 30, (38, 25), (38, 25), (-1, 0), 40, 30, [(0, 0, 40, 22, 46, 14)]),
    "dodge3": pose(66, 42, (45, 31), (45, 31), (-1, 0), 44, 9, [(34, 6, 55, 23, 30, 14), (48, 17, 70, 31, 44, 28)]),
    "hurt1": pose(60, 58, (21, 31), (21, 31), (-.53, .85), 29, 9, [(46, 3, 67, 20, 42, 12), (58, 30, 71, 44, 50, 32)]),
    "hurt2": pose(80, 59, (2, 22), (2, 22), (0, -1), 25, 36, [(8, 30, 20, 46, 24, 32)], flip=True),
    "shift1": pose(78, 70, (34, 35), (34, 35), (0, -1), 38, 34, [(0, 27, 18, 41, 22, 30), (0, 43, 18, 59, 24, 44)]),
})

# --- (first tick, pose, shift x, y, pull on hair and coat x, y, blade heat)
KEYS = {
    "attack": [(0, "light1", 2, 0, 4, 1, 0), (2, "light1", -1, 1, -1, 2, 0), (4, "light1", -2, 2, -3, 1, 1), (5, "light2", 0, 0, -6, -1, 1),
               (6, "light2", 4, 0, -4, -1, 1), (8, "light3", 4, 0, -6, 1, 1), (10, "light3", 6, 0, 3, -2, 0), (13, "light3", 5, 1, 1, 2, 0),
               (16, "p5_recover", 3, 1, -4, 2, 0), (19, "q1_stance", 1, 1, -3, 3, 0), (21, "q1_stance", 0, 0, 1, -1, 0)],
    "dodge": [(0, "dodge1", -2, 2, 0, 3, 0), (1, "dodge1", 2, 0, -3, 0, 0), (2, "dodge2", 0, -8, -2, -1, 0), (4, "dodge2", 4, -10, 0, -1, 0),
              (6, "dodge2", 4, -8, 0, 1, 0), (8, "dodge3", 4, 0, 5, -2, 0), (10, "dodge3", 1, 1, 1, 2, 0), (11, "dodge3", 0, 0, -2, 1, 0)],
    "hurt": [(0, "hurt1", 0, 0, 0, 0, 0), (2, "hurt1", -4, -3, 6, -2, 0), (4, "hurt1", -8, -4, 4, -4, 0), (6, "hurt1", -11, -1, 2, -4, 0),
             (8, "hurt2", -13, 1, 0, 3, 0), (11, "hurt2", -13, 2, 0, -1, 0), (14, "hurt2", -10, 1, 0, 1, 0), (17, "p5_recover", -4, 1, -2, 2, 0),
             (20, "q1_stance", -1, 1, -3, 3, 0), (22, "q1_stance", 0, 0, 2, -1, 0)],
    "form_shift": [(0, "p5_recover", 2, 1, 3, 2, 0), (3, "shift1", 0, 1, 3, 2, 0), (5, "shift1", 0, 0, -1, -1, 0), (9, "shift1", 0, 0, 1, -3, .5),
                   (13, "shift1", 0, -1, -1, -4, 1), (18, "shift1", 0, 0, 0, 3, 1), (22, "shift1", 0, 1, 1, 1, 0), (27, "shift1", 0, 0, -1, -1, 0),
                   (33, "shift1", 0, 1, 1, 0, 0), (38, "shift1", 0, 0, -1, -4, 1), (43, "shift1", 0, 1, 0, 3, 1), (48, "shift1", 0, 0, 1, -1, 0),
                   (52, "p5_recover", 2, 1, -3, 2, 0), (55, "p5_recover", 0, 0, 2, -1, 0), (57, "q1_stance", 0, 1, -3, 3, 0)],
}
TO_SWORD, TO_SCYTHE = 18, 43


def put(img: np.ndarray, layer: np.ndarray) -> None:
    on = layer[..., 3] > 0
    img[on] = layer[on]


def puff(img: np.ndarray, x: float, y: float, r: float, age: float, seed: int) -> None:
    """One low cloud: swells, slows, thins out."""
    r *= min(1, .5 + age / 6) * max(0, 1 - max(0, age - 4) / 12)
    if r < 1:
        return
    y -= age * .25 + r * .4
    d = np.hypot(XX - x, (YY - y) * 1.2) + (noise(XX / 3 + seed, YY / 3, 41) - .5) * 2.5
    body = (d < r) & (noise(XX / 3 + seed * 7, YY / 3, 42) > (age - 6) / 10)
    paint(img, body, DUST[1])
    paint(img, body & (YY - y > r * .3), DUST[2])
    paint(img, body & (np.hypot(XX - x + r * .25, YY - y + r * .35) < r * .5), DUST[0])


def grit(img: np.ndarray, x0: float, y0: float, t: float, n: int, way: float, seed: int, colors: tuple, speed: float = 4.) -> None:
    """Sparks thrown one way (degrees), pulled down as they go."""
    rng = np.random.default_rng(seed)
    for i in range(n):
        a, v, life = math.radians(way + rng.normal(0, 30)), speed * rng.uniform(.4, 1.3), rng.uniform(5, 14)
        if not 0 <= t <= life:
            continue
        for back in (0, .7):
            q = max(0, t - back)
            x, y = x0 + v * math.cos(a) * q, y0 + v * math.sin(a) * q + .28 * q * q
            if 0 <= x < W and 0 <= y < min(H, FLOOR + 6):
                img[int(y), int(x)] = colors[0] if t < life * .5 and not back else colors[1]


def finish(img: np.ndarray, who: np.ndarray) -> np.ndarray:
    solid = (who[..., 3] > 0) & (img == who).all(-1)
    img[(img[..., 3] > 0) & ~solid, 3] = LIGHT_ALPHA
    return img


def run(i: int) -> np.ndarray:
    """Twelve drawings: six poses, each with the hair and coat caught up a moment later. The ground slides back."""
    n, late = i // 2, i % 2
    name = "run%d" % (n + 1)
    fall, pull = ((0, (-2, 1)), (1, (-1, -2)), (-2, (1, 2)))[n % 3]
    lift = fall + ((1, 0, -2)[n % 3] if late else 0)
    who = figure(name, 0, lift, (pull[0] * (.3 if late else 1), pull[1] * (-.5 if late else 1)))
    img = np.zeros((H, W, 4), np.uint8)
    for landed in (2, 8):                    # a cloud where each foot lands, left behind
        age = (i - landed) % 12
        puff(img, 116 - age * RUN_SPEED * 1.6, FLOOR + 1, 5.5, age * 1.6, landed)
        puff(img, 108 - age * RUN_SPEED * 1.7, FLOOR + 2, 4, age * 1.8, landed + 1)
    put(img, who)
    p = POSES[name]
    tip = (p["x"] + p["fists"][0][0] + p["axis"][0] * p["reach"] - 2, FLOOR + 1)
    for born in (0, 4, 8):                   # the blade skims the stones
        age = (i - born) % 12
        grit(img, tip[0] - age * 2, tip[1], age * 1.5, 5, 205, 50 + born, (MINT, TEAL), 2.6)
    return finish(img, who)


def sweep(t: float, center: tuple, radius: float, a0: float, a1: float, width: float, burn: float, squash: float) -> np.ndarray:
    """arc() the other way round: she cuts from her right, across the front, to her left."""
    img = np.zeros((H, W, 4), np.uint8)
    arc(img, (W - 1 - center[0], center[1]), radius, a0, a1, width, t, burn, squash)
    return img[:, ::-1]


def attack(t: int, who: np.ndarray, img: np.ndarray) -> np.ndarray:
    cut = np.zeros_like(img)
    if t == 5:
        cut = sweep(t, (112, 98), 64, 0, 120, 16, 0, .42)
    elif 6 <= t < 14:
        cut = sweep(t, (114, 97), 66 + (t - 6) * .5, 4 + (t - 6) * 6, min(202, 165 + (t - 6) * 22), 24, max(0, (t - 7) / 6), .42)
    if t == 6:
        burst(img, 172, 98, 21, False, .45)
        who = two_tone(who, False)
    put(img, who)
    face = (who[..., 3] > 0) & (YY < 100)
    cut[face] = 0
    put(img, cut)
    if 6 <= t < 9:
        star(img, 176, 99, 24 - (t - 6) * 7, 9, 5 + t, TEAL)
        star(img, 176, 99, 16 - (t - 6) * 5, 8, 6 + t, WHITE)
    grit(img, 176, 99, t - 6, 22, -20, 31, (WHITE, MINT), 6)
    if t >= 5:
        puff(img, 124 + (t - 5) * .6, FLOOR + 1, 6, t - 5, 3)
    return who


def ghost(who: np.ndarray, dx: int, color: tuple, keep: float, t: int) -> np.ndarray:
    """An afterimage: the same shape in one flat colour, thinning out behind her."""
    out = np.zeros_like(who)
    on = np.roll(who[..., 3] > 0, dx, 1) & (noise(XX / 7 + t * .6, YY / 1.3, 77) < keep)
    out[on] = color
    return out


def dodge(t: int, who: np.ndarray, img: np.ndarray) -> np.ndarray:
    if 2 <= t < 10:
        fade = 1 if t < 8 else .5
        put(img, ghost(who, -34, DEEP, .5 * fade, t))
        put(img, ghost(who, -18, TEAL, .62 * fade, t))
        rng = np.random.default_rng(60 + t // 2)
        for _ in range(9):
            x, y, n = rng.integers(0, 90), rng.integers(FLOOR - 44, FLOOR - 4), rng.integers(14, 48)
            img[y, x:x + n] = WHITE if rng.random() < .4 else MINT
    if t >= 1:
        for n in range(4):                   # the floor kicks up where she left it
            puff(img, 84 - n * 9 - (t - 1) * (4 + n), FLOOR + 1, 7 - n, (t - 1) * 1.3, 20 + n)
    put(img, who)
    if t >= 8:
        puff(img, 146 + (t - 8) * 1.5, FLOOR + 1, 6, t - 8, 9)
        grit(img, 144, FLOOR, (t - 8) * 1.5, 10, -30, 12, (WHITE, MINT), 3)
    return who


def hurt(t: int, who: np.ndarray, img: np.ndarray) -> np.ndarray:
    red = ((0xff, 0xd8, 0xc0, 255), (0xc8, 0x2c, 0x3c, 255))
    if t < 2:
        burst(img, 122, 92, 31, t == 1, .8)
        who = two_tone(who, t == 1)
    put(img, who)
    if t < 5:
        star(img, 128, 92, 26 - t * 5, 9, 41 + t, red[1])
        star(img, 128, 92, 17 - t * 4, 8, 42 + t, WHITE)
    grit(img, 124, 92, t, 26, -150, 43, red, 5)
    if t >= 7:                               # her back foot digs in
        puff(img, 80 - (t - 7) * .8, FLOOR + 1, 6, t - 7, 5)
        puff(img, 73 - (t - 7) * 1.3, FLOOR + 2, 4.5, t - 7, 6)
    return who


def sword(img: np.ndarray, x: int, y: int, tall: int, hot: bool) -> None:
    """Vigil's other form, upright in her fist: grip, gold guard, a straight pale blade."""
    layer = np.zeros_like(img)
    layer[y - 3:y + 8, x:x + 2] = HAFT
    layer[y + 8:y + 10, x:x + 2] = GOLD
    layer[y - 6:y - 4, x - 4:x + 6] = GOLD
    layer[y - 6 - tall:y - 6, x - 1:x + 1] = IVORY
    layer[y - 6 - tall:y - 6, x + 1:x + 3] = (0xb8, 0xa4, 0xa8, 255)
    layer[y - 8 - tall:y - 6 - tall, x:x + 2] = IVORY
    if hot:
        layer[layer[..., 3] > 0] = WHITE
    on = layer[..., 3] > 0
    grown = on | np.roll(on, 1, 0) | np.roll(on, -1, 0) | np.roll(on, 1, 1) | np.roll(on, -1, 1)
    layer[grown & ~on] = TEAL if hot else INK
    put(img, layer)


def form_shift(t: int, who: np.ndarray, img: np.ndarray, key: tuple) -> np.ndarray:
    p = POSES["shift1"]
    x, y = p["x"] + p["fists"][0][0], FLOOR - p["base"] + 1 + p["fists"][0][1] + key[3]
    if key[1] == "shift1" and TO_SWORD <= t < TO_SCYTHE:
        p["reach"], p["butt"] = -200, -200   # she alone; the sword goes into her fist
        who = figure(*key[1:4], (key[4], key[5]), 0)
        p["reach"], p["butt"] = 38, 34
        blade = np.zeros_like(img)
        sword(blade, x, y, round(30 * min(1, (t - TO_SWORD + 1) / 3)), t < TO_SWORD + 4 or t >= TO_SCYTHE - 4)
        fist = (abs(XX - x) <= 3) & (abs(YY - y) <= 3) & (who[..., 3] > 0)
        blade[fist] = 0
        put(who, blade)
    for change in (TO_SWORD, TO_SCYTHE):
        s = t - change
        if -11 <= s < 0:                     # light runs up the weapon and is drawn in
            base.gather(img, (x, y - 14), s + 11)
        if 0 <= s < 3:
            burst(img, x, y - 14, 51 + change, s == 1, .8)
        if s in (0, 1):
            who = two_tone(who, s == 1)
        if 0 <= s < 9:
            e = np.hypot(XX - x, YY - y + 14)
            ring = 12 + 46 * (1 - math.exp(-s / 3))
            paint(img, abs(e - ring) < 3 - s * .3, MINT if s < 4 else TEAL)
    put(img, who)
    for change in (TO_SWORD, TO_SCYTHE):
        s = t - change
        if 0 <= s < 3:
            star(img, x, y - 14, 34 - 9 * s, 10, 61 + s, TEAL)
            star(img, x, y - 14, 24 - 7 * s, 8, 62 + s, WHITE)
        grit(img, x, y - 14, s, 26, -90, change, (WHITE, TEAL), 5)
        grit(img, x, y - 14, s, 18, 90, change + 1, (WHITE, TEAL), 3)
    return who


def frame(clip: str, t: int) -> np.ndarray:
    if clip == "run":
        return run(t % 12)
    key = [k for k in KEYS[clip] if k[0] <= t][-1]
    who = figure(key[1], key[2], key[3], (key[4], key[5]), key[6])
    img = np.zeros((H, W, 4), np.uint8)
    if clip == "form_shift":
        who = form_shift(t, who, img, key)
    else:
        who = {"attack": attack, "dodge": dodge, "hurt": hurt}[clip](t, who, img)
    return finish(img, who)


def export(sheet: dict) -> None:
    out = ROOT / "game/assets/characters/seris/pixel/seris_64/drawn"
    clips = sheet["facings"]["front_right"]
    clips["run"] = []
    for i in range(12):
        name = "front_right_run_%d.png" % i
        Image.fromarray(frame("run", i)).save(out / name)
        clips["run"].append("drawn/" + name)
    for clip, length in LENGTHS.items():
        clips[clip] = []
        for t in range(length):
            Image.fromarray(frame(clip, t)).save(out / ("front_right_%s_%d.png" % (clip, t)))
            clips[clip].append("drawn/front_right_%s_%d.png" % (clip, t))


def main() -> None:
    args = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--"))
    play = []
    for clip in args.get("clip", "run,attack,dodge,hurt,form_shift").split(","):
        play += [(base.frame(-50 + i * 5), 80) for i in range(4 if clip != "run" else 0)]
        if clip == "run":
            play += [(frame("run", i), 30) for i in range(48)]
        else:
            play += [(frame(clip, t), 20 if t % 6 else 30) for t in range(LENGTHS[clip])]   # a little slower than 60 fps
    pics = []
    for pic, _ in play:
        img = Image.new("RGBA", (W, H), (43, 46, 62, 255))
        ImageDraw.Draw(img).rectangle((0, FLOOR - 30, W, H), fill=(52, 55, 74, 255))
        img.alpha_composite(Image.fromarray(rite.shadow_of(pic)))
        pic = pic.copy()
        pic[..., 3] = np.where(pic[..., 3] > 0, 255, 0)
        img.alpha_composite(Image.fromarray(pic))
        pics.append(img.resize((W * 4, H * 4), Image.NEAREST).convert("RGB").quantize(80, dither=Image.Dither.NONE))
    pics[0].save(args["gif"], save_all=True, append_images=pics[1:], duration=[d for _, d in play], loop=0)


if __name__ == "__main__":
    main()
