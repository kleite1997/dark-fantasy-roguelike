"""The dark form's own moves, front-right: stance, low flight, double cut, heavy slam, melting into shadow, hurt, the
silent rite and the way back. Drawn poses (seris_64_src/heavy/dark_*.png, read with read_pose.py --like=dark_a.png) and
the same scythe, drag, gravity and impact frames as the other moves; her light is turned inside out: black fire, thin
burning edges.

    python tools/art_pipeline/dark_moves.py --gif=/tmp/dark.gif [--clip=attack,heavy_attack]
"""
import math
import sys

import numpy as np
from PIL import Image, ImageDraw

import heavy_attack as base
import special_attack as rite
from animate_set import DEEP, INK, MINT, ROOT, TEAL
from heavy_attack import DARK, FLOOR, H, POSES, W, WHITE, XX, YY, arc, dust, figure, noise, paint, shake
from moves import finish, ghost, grit, pose, put, sweep
from special_attack import MID, burst, star, two_tone
from transform import NIGHT, alive, black_fire, night_steel, pool, rim, tips

LENGTHS = {"attack": 28, "heavy_attack": 62, "dodge": 12, "hurt": 24, "special": 124, "end": 34}
RUN_DRAWINGS, IDLE_DRAWINGS = 20, 36         # both at 30 fps
HEAVY_HIT = 25
CUTS = [36, 41, 45, 49, 52, 55, 58]          # the rite: seven cuts, no bell answers; at HIT all of them open at once
HIT = 78
IMPACT = {"heavy_attack": [(HEAVY_HIT, 2, 1)], "special": [(HIT, 3, 1), (HIT + 3, 4, 0)]}


def dark(x: int, bottom: int, lead: tuple, back: tuple, axis: tuple, reach: int, butt: int, loose: list, **more) -> dict:
    return pose(x, bottom, lead, back, axis, reach, butt, loose, look=night_steel, **more)


POSES.update({
    "dark_stance2": dark(52, 87, (76, 47), (38, 51), (98, -12), 26, 14, [(0, 0, 33, 43, 43, 26), (5, 44, 30, 79, 42, 50)]),
    "dark_stance3": dark(52, 66, (74, 39), (35, 45), (94, -14), 27, 14, [(4, 12, 33, 42, 42, 26), (4, 42, 28, 65, 40, 46)]),
    "dark_glide1": dark(44, 70, (43, 53), (43, 53), (-97, -10), 34, 44, [(0, 2, 44, 28, 54, 22), (0, 28, 40, 48, 50, 40)], flip=True),
    "dark_glide2": dark(48, 78, (33, 55), (33, 55), (-47, 7), 30, 14, [(4, 0, 45, 30, 54, 22), (5, 30, 40, 50, 48, 44)], flip=True),
    "dark_light1": dark(50, 85, (23, 43), (23, 43), (-30, 12), 27, 10, [(5, 0, 42, 36, 50, 34), (4, 48, 36, 84, 46, 60)], flip=True),
    "dark_light2": dark(58, 59, (83, 31), (83, 31), (1, 0), 27, 7, [(0, 3, 40, 34, 46, 20), (0, 36, 38, 52, 46, 44)]),
    "dark_light3": dark(50, 104, (90, 14), (60, 43), (89, -93), 24, 16, [(8, 8, 42, 41, 52, 28), (10, 55, 42, 88, 56, 58), (70, 38, 98, 80, 66, 50)]),
    "dark_heavy1": dark(46, 92, (25, 22), (40, 15), (-66, 34), 30, 22, [(3, 48, 34, 92, 36, 42)]),
    "dark_heavy2": dark(50, 96, (81, 36), (73, 58), (29, -94), 26, 16, [(0, 15, 24, 78, 36, 50)]),
    "dark_heavy3": dark(58, 89, (68, 89), (35, 89), (97, 6), 30, 16, [(15, 0, 76, 36, 52, 46), (10, 36, 38, 70, 44, 58)], buried=True, front=True),
    "dark_heavy4": dark(62, 80, (32, 37), (32, 37), (-63, -64), 32, 36, [(2, 34, 24, 70, 28, 34), (68, 56, 92, 82, 64, 56)], flip=True),
    "dark_dodge1": dark(50, 58, (40, 48), (40, 48), (-1, 0), 38, 46, [(16, 8, 50, 34, 58, 24)], flip=True),
    "dark_hurt1": dark(60, 77, (18, 54), (18, 54), (-99, 49), 24, 54, [(50, 2, 92, 34, 44, 20), (54, 34, 92, 60, 50, 36)]),
    "dark_special1": dark(52, 96, (84, 42), (84, 42), (0, -1), 36, 40,
                          [(0, 3, 24, 38, 34, 24), (64, 3, 82, 34, 52, 24), (2, 45, 36, 88, 46, 54), (60, 48, 80, 84, 54, 52)], front=True),
    "dark_special2": dark(48, 70, (97, 47), (91, 47), (1, 0), 24, 84, [(4, 0, 45, 30, 54, 30), (70, 2, 98, 34, 60, 28), (4, 38, 40, 58, 50, 46)]),
    "dark_special3": dark(56, 74, (14, 35), (19, 35), (-1, 0), 27, 8, [(62, 6, 102, 38, 52, 20), (66, 39, 100, 64, 56, 44)], flip=True, front=True),
    "dark_special4": dark(52, 74, (73, 37), (73, 44), (0, -1), 38, 28, [(8, 28, 34, 58, 42, 26), (0, 58, 30, 78, 40, 56), (74, 58, 89, 72, 66, 56)], front=True),
})

# --- (first tick, pose, shift x, y, pull on hair and coat x, y, blade heat)
KEYS = {
    "attack": [(0, "dark_light1", 4, 2, 4, 1, 0), (2, "dark_light1", -2, 0, -2, 2, 0), (4, "dark_light1", -4, 1, -3, -2, 1),
               (6, "dark_light2", 2, 0, -6, 0, 1), (8, "dark_light2", 6, 0, -3, -2, 1), (10, "dark_light2", 7, 1, 2, 2, .5),
               (12, "dark_light3", 4, 2, 2, 6, 1), (14, "dark_light3", 4, -4, 1, 5, 1), (16, "dark_light3", 3, -5, -2, -1, .5), (18, "dark_light3", 2, -2, -1, -4, 0),
               (20, "dark_stance3", 5, 2, 3, -5, 0), (23, "dark_stance3", 2, 0, -2, 2, 0), (25, "dark_a", 0, 1, 2, 2, 0)],
    "heavy_attack": [(0, "dark_stance3", -2, 1, 3, 2, 0), (3, "dark_heavy1", 3, 2, 4, 3, 0), (6, "dark_heavy1", 0, 0, -1, -2, 0), (9, "dark_heavy1", -1, 1, 1, 2, .5),
                     (12, "dark_heavy1", -2, 1, -1, -1, 1), (15, "dark_heavy1", 2, 1, -3, 4, 1), (16, "dark_heavy2", -8, -6, 2, 5, 1),
                     (18, "dark_heavy2", -3, -16, 2, 2, 1), (20, "dark_heavy2", 2, -20, 0, -2, 1), (22, "dark_heavy2", 6, -16, 0, -5, 1), (24, "dark_heavy3", 0, -14, 0, -6, 1),
                     (HEAVY_HIT, "dark_heavy3", 0, 0, 0, -4, 1), (29, "dark_heavy3", 0, 1, 1, 1, 1), (32, "dark_heavy3", 0, 1, -1, 5, .5), (36, "dark_heavy3", 0, 1, 0, 2, 0),
                     (42, "dark_heavy4", 2, 1, 3, -3, 0), (45, "dark_heavy4", 0, 0, -1, 2, 0), (50, "dark_heavy4", 0, 1, 1, 0, 0),
                     (54, "dark_stance3", 3, 1, -4, 3, 0), (57, "dark_stance3", 1, 0, 2, -1, 0), (59, "dark_a", 0, 1, -2, 2, 0)],
    "hurt": [(0, "dark_hurt1", 2, 0, 0, 0, 0), (2, "dark_hurt1", -4, -2, 5, -2, 0), (4, "dark_hurt1", -8, -3, 4, -4, 0), (7, "dark_hurt1", -11, 0, 1, -3, 0),
             (10, "dark_hurt1", -12, 1, -1, 3, 0), (13, "dark_stance3", -10, 2, -4, 3, 0), (16, "dark_stance3", -5, 1, 3, 1, 0), (19, "dark_a", -2, 1, -2, 2, 0),
             (22, "dark_a", 0, 0, 1, -1, 0)],
    "special": [(0, "dark_stance3", 0, 2, 2, 3, 0), (4, "dark_stance2", 0, 0, 0, 5, 0), (7, "dark_special1", 0, 0, 0, 6, 0), (10, "dark_special1", 0, -5, 0, 4, 0),
                (14, "dark_special1", 0, -9, 0, 1, 0), (18, "dark_special1", 0, -11, 0, -2, 0), (23, "dark_special1", 0, -12, 0, -4, .5), (28, "dark_special1", 0, -12, 0, -5, 1),
                (32, "dark_special1", 0, -11, 0, 2, 1),
                (36, "dark_special2", 22, 0, -5, 0, 1), (41, "dark_special3", -22, 0, 5, 0, 1), (45, "dark_special2", 24, -8, -5, 2, 1), (49, "dark_special3", -24, 0, 5, -1, 1),
                (52, "dark_special2", 18, -4, -5, 1, 1), (55, "dark_special3", -18, -6, 5, 1, 1), (58, "dark_special2", 12, 0, -6, 0, 1),
                (62, "dark_special4", 3, 0, 4, -4, 1), (64, "dark_special4", 0, 1, -2, 2, .5), (67, "dark_special4", 0, 1, 1, 0, 0), (71, "dark_special4", 0, 0, 0, -1, 0),
                (75, "dark_special4", 0, -3, 0, 2, 1), (HIT, "dark_special4", 0, 1, 0, -5, 1), (HIT + 7, "dark_special4", 0, 1, 0, -6, .5), (HIT + 11, "dark_special4", 0, 0, -1, -4, 0),
                (HIT + 16, "dark_special4", 0, 0, 1, -2, 0), (HIT + 21, "dark_special4", 0, 1, 0, 2, 0), (HIT + 30, "dark_special4", 0, 1, 0, 0, 0),
                (HIT + 36, "dark_stance3", 0, 1, -3, 3, 0), (HIT + 40, "dark_stance3", 0, 0, 2, -1, 0), (HIT + 43, "dark_a", 0, 1, -2, 2, 0)],
}
# The hanging cuts of the rite: where the line passes and its angle.
LINES = [(104, 86, -16), (104, 78, 24), (112, 70, -48), (96, 92, 4), (118, 80, 66), (88, 76, -74), (104, 82, -3)]


def inside_out(img: np.ndarray, layer: np.ndarray) -> None:
    """Her cut: the light's heart is black, its edge burns."""
    for was, now in ((WHITE, NIGHT[0]), (MINT, WHITE), (TEAL, MINT), (DEEP, TEAL), (DARK, DEEP)):
        img[(layer == was).all(-1)] = now


def held(img: np.ndarray, center: tuple, radius: float, a0: float, a1: float, width: float, t: float, burn: float, squash: float,
         back: bool = False) -> None:
    layer = np.zeros_like(img)
    if back:
        layer = sweep(t, center, radius, a0, a1, width, burn, squash)
    else:
        arc(layer, center, radius, a0, a1, width, t, burn, squash)
    inside_out(img, layer)


def smoke(img: np.ndarray, x: float, y: float, size: float, age: float, seed: int) -> None:
    """A wisp of shadow left in the air: it rises, thins out and shows its burning rim."""
    if not 0 <= age < 16:
        return
    r = size * (.7 + age * .06) * (1 - age / 18)
    d = np.hypot((XX - x) * .8, (YY - y + age * .7) * 1.25) + (noise(XX / 3 + seed, YY / 3 - age * .3, seed) - .5) * 9
    ash = noise(XX / 3 + seed, YY / 3 + age * .2, seed + 1) > age / 17
    paint(img, (d < r) & ash, TEAL if age < 6 else DEEP)
    paint(img, (d < r - 1.5) & ash, NIGHT[0])


def crack(img: np.ndarray, line: tuple, width: float, color: tuple, core: tuple, reach: float = 120) -> None:
    x, y, angle = line
    a = math.radians(angle)
    u = (XX - x) * math.cos(a) + (YY - y) * math.sin(a)
    v = abs((YY - y) * math.cos(a) - (XX - x) * math.sin(a))
    ends = []                                # it thins to a point before the canvas ends, so no edge shows in a wide view
    for way in (-1, 1):
        dx, dy = way * math.cos(a), way * math.sin(a)
        across = ((W - 4 - x) / dx if dx > 0 else (4 - x) / dx) if abs(dx) > 1e-6 else reach
        down = ((H - 4 - y) / dy if dy > 0 else (4 - y) / dy) if abs(dy) > 1e-6 else reach
        ends.append(min(reach, across, down))
    k = np.where(u < 0, -u / ends[0], u / ends[1])
    lens = (width + 1) * np.clip(1 - k ** 2, 0, 1)
    paint(img, (v < lens) & (k < 1), color)
    paint(img, (v < lens - 1) & (k < 1), core)


def melt(who: np.ndarray, sunk: float, t: int) -> np.ndarray:
    """She goes down into her own shadow: everything slides under the floor, wavering where it goes in."""
    out = np.zeros_like(who)
    ys = (YY - sunk).astype(int)
    xs = np.clip((XX + 3 * np.sin(YY * .35 + t) * np.clip((YY - FLOOR + 30) / 30, 0, 1)).astype(int), 0, W - 1)
    ok = (ys >= 0) & (YY <= FLOOR)
    out[ok] = who[ys[ok], xs[ok]]
    return out


def small_pool(img: np.ndarray, x: float, wide: float, t: float) -> None:
    a = np.arctan2((YY - FLOOR) / .22, XX - x)
    e = np.hypot(XX - x, (YY - FLOOR) / .22)
    edge = wide * (.75 + .45 * noise(a * 3 + 20, a * 0 + t * .3, 97))
    paint(img, (e < edge + 1.6) & (YY < H - 2), TEAL)
    paint(img, (e < edge) & (YY < H - 2), NIGHT[0])


def run(i: int) -> np.ndarray:
    """She pushes off once and flies low over the stones; the shadow she tears loose stays behind."""
    img = np.zeros((H, W, 4), np.uint8)
    if i < 5:
        name, lift, pull = "dark_glide2", (1, -1, -3, -5, -7)[i], ((2, 3), (0, 2), (-2, 1), (-3, 0), (-3, -1))[i]
    else:
        k = (i - 5) / 15
        name = "dark_glide1"
        lift = round(-7 * math.sin(k * math.pi) + 2 * k)
        pull = (round(2 * math.sin(k * 9)), round(3 * math.cos(k * 7)))
    who = alive(figure(name, 0, lift, pull), i * 2)
    small_pool(img, 104, 30 - abs(lift) * 1.5, i * .63)
    for born in range(0, RUN_DRAWINGS, 2):
        age = (i - born) % RUN_DRAWINGS
        smoke(img, 84 - age * 7, FLOOR - 26 + 18 * math.sin(born * 2.1), 8, age, born)
    on = ghost(who, -16, NIGHT[0], .6, i)
    on[YY > FLOOR - 34] = 0                  # her hair and coat only, no second blade
    rim(img, on, DEEP)
    put(img, on)
    age = i - 1
    if 0 <= age < 9:                         # the push: the floor answers
        black_fire(img, 62 - age * 7, FLOOR + 2, age * 1.6, .35)
        grit(img, 60 - age * 7, FLOOR, age * 1.5, 9, 215, 12, (WHITE, MINT), 3)
    put(img, who)
    return finish(img, who)


def idle(i: int) -> np.ndarray:
    """Weight sinks into the front leg and comes back; the fire never rests."""
    k = i / IDLE_DRAWINGS
    low = .5 - .5 * math.cos(k * math.tau)
    name, dy = ("dark_stance3", round(-3 + 3 * (low - .72) / .28)) if low > .72 else ("dark_a", round(3 * low / .72))
    who = alive(figure(name, 0, dy, (round(-1.5 + 1.5 * math.sin(k * math.tau * 2)), round(-3 * math.sin(k * math.tau)))), round(k * 80))
    img = np.zeros((H, W, 4), np.uint8)
    tips(img, who, round(k * 72))
    put(img, who)
    return finish(img, who)


def attack(t: int, who: np.ndarray, img: np.ndarray) -> np.ndarray:
    cut = np.zeros_like(img)
    if t in (4, 5):
        held(cut, (112, 98), 66, 0, 70 + (t - 4) * 60, 16, t, 0, .4, True)
    elif 6 <= t < 14:
        held(cut, (118, 97), 74 + (t - 6) * .5, 4 + (t - 6) * 6, min(205, 170 + (t - 6) * 20), 28, t, max(0, (t - 7) / 7), .4, True)
    if t in (6, 7):
        burst(img, 176, 98, 21 + t, t == 6, .5)
    rise = np.zeros_like(img)
    if t == 11:
        held(rise, (114, 76), 70, -330, -210, 16, t, 0, .72, True)
    elif 12 <= t < 22:                       # the second cut comes up from the floor, over her head
        held(rise, (114, 76), 74 + (t - 12) * .5, -330 + (t - 12) * 5, -136, 30, t, max(0, (t - 14) / 8), .72, True)
    put(img, rise)
    if t in (12, 13):
        burst(img, 164, 70, 31 + t, t == 12, .6)
    if t in (6, 12):
        who = two_tone(who, True)
    put(img, who)
    cut[(who[..., 3] > 0) & (YY < 100)] = 0
    put(img, cut)
    for hit, x, y in ((6, 178, 98), (12, 166, 62)):
        s = t - hit
        if 0 <= s < 4:
            star(img, x, y, 27 - s * 6, 9, 5 + t, TEAL)
            star(img, x, y, 18 - s * 5, 8, 6 + t, WHITE)
        grit(img, x, y, s, 22, -25 if hit == 6 else -80, 31 + hit, (WHITE, MINT), 6)
    for n in range(3):
        smoke(img, 92 - n * 12 - (t - 6) * 2, FLOOR - 12 - n * 9, 9 - n, t - 6 - n, 40 + n)
    return who


def tumble(who: np.ndarray, turns: int) -> np.ndarray:
    """Head over heels: a quarter turn keeps every pixel whole."""
    out = np.zeros_like(who)
    out[:, 30:30 + H] = np.rot90(who[:, 30:30 + H], turns)
    return out


def heavy(t: int, who: np.ndarray, img: np.ndarray) -> np.ndarray:
    s = t - HEAVY_HIT
    ground = (182, FLOOR + 5)
    whole = next((mode for at, n, mode in IMPACT["heavy_attack"] if at <= t < at + n), None)
    if whole is not None:
        held(img, (128, 88), 72, -170, 36, 34, t, 0, .95)
        flat = two_tone(who, True)
        put(img, flat)
        star(img, *ground, 46, 11, 3, WHITE)
        star(img, *ground, 26, 9, 5, INK)
        return flat
    if s < 0:
        small_pool(img, 100, 46 * min(1, t / 12) * (1 if t < 16 else max(0, 1 - (t - 16) / 7)), t * .3)
        if 5 <= t < 17:                      # the floor's shadow is drawn up along the blade
            base.gather(img, (46, 58), (t - 5) * 1.2)
            for n in range(3):
                black_fire(img, 62 + n * 38, FLOOR - 2 + (n % 2) * 6, 3 + 2 * math.sin(t * .5 + n), .3 + t * .02)
        if t in (16, 17):
            burst(img, 98, FLOOR - 8, 8, t == 16, .8)
        if 16 <= t < 25:
            for n in range(5):
                smoke(img, 84 + n * 9, FLOOR - 4 - n * 8, 9, t - 16 - n * .7, 60 + n)
        if 16 <= t < 24:                     # over she goes, the blade draws the wheel
            who = tumble(who, 1 if t < 18 else 0 if t < 21 else -1)
            tip = -150 + (t - 16) * 30
            held(img, (108, 72), 66, tip - min(150, 60 + (t - 16) * 30), tip, 20, t, 0, .96)
        elif t == 24:
            held(img, (124, 80), 68, -168, 20, 30, t, 0, .96)
        if t in (3, 4, 5):
            held(img, (98, 80), 54, -100 - (t - 3) * 30, -20, 9, t, .2 + (t - 3) * .2, .95)
        put(img, who)
        return who
    base.ring(img, *ground, s - 1)
    if s < 18:
        held(img, (128, 88), 72 + s * .3, -165 + s * 2, 38, 32, t, max(0., (s - 2) / 15), .95)
    black_fire(img, *ground, (s - 2) * .7, 1.25)
    for n in range(4):                       # black fire runs back past her along the crack
        black_fire(img, 150 - n * 34, FLOOR - 7, (s - 5 - n * 2.5) * .8, .75 - n * .08)
    if s < 6:
        tone = who[..., :3].astype(int).sum(-1)
        who[(who[..., 3] > 0) & (tone > 120)] = MINT
        who[(who[..., 3] > 0) & (tone > 330)] = WHITE
    put(img, who)
    for n in range(3):
        black_fire(img, 206 - n * 58, FLOOR + 10, (s - 7 - n * 3) * .8, .5)
    dust(img, *ground, s - 2)
    base.debris(img, *ground, s - 2)
    base.sparks(img, *ground, s - 2)
    return who


def dodge(t: int, img: np.ndarray) -> np.ndarray:
    """She is not there: down into the shadow, along the floor, up again."""
    if t < 3:
        who = melt(figure("dark_dodge1", t * 3, 6, (-3, -2)), (0, 16, 38)[t], t)
    elif t < 8:
        who = np.zeros_like(img)
    else:
        who = melt(figure("dark_stance3", 4 - (t - 8), 0, (-4, 5 - (t - 8) * 2)), (44, 20, 5, 0)[t - 8], t)
    wide = (30, 40, 46, 44, 42, 42, 44, 46, 42, 36, 26, 12)[t]
    for n in range(4):                       # what she leaves where she was
        smoke(img, 84 - t * 5 - n * 9, FLOOR - 10 - n * 11, 11 - n, t - n * .6, 80 + n)
    small_pool(img, 108, wide, t)
    if 2 <= t < 10:
        rng = np.random.default_rng(160 + t // 2)
        for _ in range(9):
            x, y, n = rng.integers(0, 80), rng.integers(FLOOR - 14, FLOOR + 6), rng.integers(18, 52)
            img[y, x:x + n] = WHITE if rng.random() < .3 else TEAL
    if 3 <= t < 9:                           # only the eyes and the fire of her hair run over the floor
        black_fire(img, 96, FLOOR, 3 + t % 3, .3)
        black_fire(img, 112, FLOOR + 1, 4 + t % 2, .38)
        img[FLOOR - 1 + t % 2, 122:126] = img[FLOOR - 1 + t % 2, 129:132] = WHITE
    if t in (2, 8):
        star(img, 108, FLOOR - 4, 24, 9, t, TEAL)
        star(img, 108, FLOOR - 4, 15, 8, t + 1, WHITE)
    grit(img, 112, FLOOR - 2, t - 8, 18, -90, 14, (WHITE, MINT), 5)
    put(img, who)
    return who


def hurt(t: int, who: np.ndarray, img: np.ndarray) -> np.ndarray:
    red = ((0xff, 0xd8, 0xc0, 255), (0xc8, 0x2c, 0x3c, 255))
    if t < 2:
        burst(img, 122, 82, 31, t == 1, .85)
        who = two_tone(who, t == 1)
    for n in range(5):                       # the fire is blown off her
        smoke(img, 118 + t * (2 + n * .4), 60 + n * 11, 9 - n % 3, t - 1 - n * .5, 90 + n)
    put(img, who)
    if t < 5:
        star(img, 126, 84, 28 - t * 5, 9, 41 + t, red[1])
        star(img, 126, 84, 18 - t * 4, 8, 42 + t, WHITE)
    grit(img, 122, 84, t, 26, -150, 43, red, 5)
    grit(img, 122, 84, t, 14, -30, 44, (WHITE, TEAL), 5)
    if t >= 8:
        for n in range(2):
            smoke(img, 84 - (t - 8) * (1 + n * .5), FLOOR - 2, 7, t - 8, 95 + n)
    return who


def eclipse(img: np.ndarray, t: int) -> None:
    """A black sun opens behind her, its crown burning."""
    grow = np.clip((t - 8) / 14, 0, 1) if t < 60 else 1 - np.clip((t - 60) / 14, 0, 1)
    r = 46 * (1 - (1 - grow) ** 2)
    if r < 2:
        return
    a, d = np.arctan2(YY - 58, XX - 104), np.hypot(XX - 104, YY - 58)
    crown = 13 * (noise(a * 4.3 + 30, d / 16 - t * .22, 131) ** 1.4) * grow
    crown += 9 * np.clip(noise(a * 9 + 60, a * 0 + t * .12, 132) - .55, 0, 1) / .45
    paint(img, d < r + crown, DEEP)
    paint(img, d < r + crown * .7, TEAL)
    paint(img, d < r + crown * .35, MINT)
    paint(img, d < r + 1.5, WHITE)
    paint(img, d < r, NIGHT[0])


def special(t: int, who: np.ndarray, img: np.ndarray) -> np.ndarray:
    s = t - HIT
    whole = next((mode for at, n, mode in IMPACT["special"] if at <= t < at + n), None)
    hung = [i for i, c in enumerate(CUTS) if c <= t]
    if whole is not None:                    # every cut opens
        for i in hung:
            crack(img, LINES[i], 5 if whole == 1 else 8 - s * .4, INK if whole == 0 else TEAL, INK if whole == 0 else WHITE, 150)
        who = two_tone(who, whole == 1)
        put(img, who)
        return who
    if s < 0:
        pool(img, t, 76 * np.clip(t / 16, 0, 1) * (1 if t < 62 else 1 - (t - 62) / 30))
        eclipse(img, t)
        if 4 <= t < 34:
            rng = np.random.default_rng(171)
            for _ in range(int(30 * min(1, t / 20))):    # shadow falls upward
                x, speed, size, phase = 104 + rng.normal(0, 34), rng.uniform(1.5, 4.5), rng.integers(4, 13), rng.uniform(0, 110)
                y = int(FLOOR + 2 - (t * speed + phase) % 112)
                img[max(0, y):max(0, y + size), int(np.clip(x, 0, W - 1))] = NIGHT[0] if rng.random() < .5 else TEAL
            for n in range(4):
                black_fire(img, 48 + n * 37, FLOOR - 4 + (n % 2) * 9, 3 + 2 * math.sin(t * .4 + n * 2), .5 * min(1, t / 16))
        if t in (7, 8, 33, 34):
            burst(img, 104, 74, 5 + t, t % 2 == 1, .8 if t < 9 else 1.1)
            who = two_tone(who, t % 2 == 1)
    fresh = next((i for i, c in enumerate(CUTS) if 0 <= t - c < 2), None)
    if s < 0:
        for i in hung:                       # the cuts hang in the air behind and wait
            q = t - CUTS[i]
            wide = 4 - q if q < 3 else .3 + .5 * (noise(np.array([t * .35 + i * 9.]), np.array([0.]), 133)[0] > .6)
            if t >= 66:
                wide += (t - 66) * .05
            crack(img, LINES[i], wide, TEAL, WHITE)
        if fresh is not None:
            side = 1 if fresh % 2 == 0 else -1
            trail = ghost(who, -side * 26, DEEP, .55, t)
            put(img, ghost(who, -side * 50, DEEP, .3, t))
            put(img, trail)
            put(img, ghost(who, -side * 13, TEAL, .6, t))
            x, y, a = LINES[fresh]
            px = 104 + side * 62
            star(img, px, y + (px - x) * math.tan(math.radians(a)) if abs(a) < 45 else y - 20, 26 - (t - CUTS[fresh]) * 8, 9, t, WHITE)
            if t == CUTS[fresh]:
                who = two_tone(who, fresh % 2 == 1)
        elif 36 <= t < 62:
            who = alive(who, t)
        if 62 <= t < 65:
            for n in range(4):
                smoke(img, 90 + n * 12, FLOOR - 6 - n * 6, 9, t - 62 + n, 150 + n)
        if 9 <= t < 74 and fresh is None and t not in (33, 34):
            rim(img, who, TEAL)              # she stays readable before the black sun
        put(img, who)
        if 64 <= t < HIT:
            base.gather(img, (125, 78), (t - 64) * 1.1)
        return who
    q = s - 7                                # the wounds in the air burn out as black fire
    rite.shock(img, q)
    for i, line in enumerate(LINES):
        if q < 9:
            crack(img, line, max(0, 5 - q * .7), TEAL if q < 5 else DEEP, NIGHT[0], 130 - q * 6)
    spots = [(104 + 86 * math.cos(a), MID[1] + 21 * math.sin(a), math.sin(a)) for a in (i * math.tau / 7 + .3 for i in range(7))]
    for n, (x, y, depth) in enumerate(spots):
        if depth <= 0:
            black_fire(img, x, y + 2, (q - n) * .65, 1.15)
    black_fire(img, 104, MID[1] - 4, q * .5, 1.5)
    if q < 5:
        tone = who[..., :3].astype(int).sum(-1)
        who[(who[..., 3] > 0) & (tone > 90)] = MINT
        who[(who[..., 3] > 0) & (tone > 330)] = WHITE
    else:
        who = alive(who, t)
    put(img, who)
    for n, (x, y, depth) in enumerate(spots):
        if depth > 0:
            black_fire(img, x, y + 4, (q - 1 - n) * .7, .6)
    dust(img, MID[0], MID[1] + 6, q)
    rite.stones(img, q)
    rite.embers(img, q)
    return who


def end(t: int, img: np.ndarray) -> np.ndarray:
    """The way back: the night burns off her from the horns down and leaves the girl."""
    k = t / 22
    dark_one, girl = figure("dark_a", 0, 1, (0, round(-4 + 5 * abs(math.sin(t * .3))))), figure("q1_stance", 0, 1 if t < 28 else 0, (0, 3 if t < 26 else -1))
    line = 50 + (FLOOR - 46) * k + (noise(XX / 6, YY / 6 - t * .1, 141) - .5) * 26
    gone = YY < line
    who = np.where(gone[..., None], girl, 0).astype(np.uint8)
    rest = np.where(gone[..., None], 0, alive(dark_one, t)).astype(np.uint8)
    edge = (rest[..., 3] > 0) & (YY < line + 3.5)
    for n in range(9):
        smoke(img, 74 + n * 8, 50 + (FLOOR - 46) * min(1, k * .9) + 6 * math.sin(n * 2.), 8, (t + n * 2) % 12 if t < 24 else 10 + (t - 24) + n % 3, 100 + n)
    if t in (0, 1):
        burst(img, 104, 74, 9, t == 1, .8)
    put(img, who)
    put(img, rest)
    img[edge] = WHITE if t % 4 < 2 else MINT
    who[rest[..., 3] > 0] = rest[rest[..., 3] > 0]
    rng = np.random.default_rng(143)
    for i in range(34):                      # embers go up from where it burns
        born, x = rng.uniform(0, 22), rng.uniform(64, 150)
        age = t - born
        if 0 <= age < 12:
            y = 50 + (FLOOR - 46) * born / 22 - age * 2.2
            if 0 <= int(y) < H:
                img[int(y), int(x + 2 * math.sin(age * .6 + i))] = WHITE if age < 4 else MINT if age < 8 else TEAL
    return who


def frame(clip: str, t: int) -> np.ndarray:
    if clip == "run":
        return run(t % RUN_DRAWINGS)
    if clip == "idle":
        return idle(t % IDLE_DRAWINGS)
    img = np.zeros((H, W, 4), np.uint8)
    if clip in ("dodge", "end"):
        who = {"dodge": dodge, "end": end}[clip](t, img)
        return finish(img, who)
    key = [k for k in KEYS[clip] if k[0] <= t][-1]
    who = figure(key[1], key[2], key[3], (key[4], key[5]), key[6])
    if clip != "special":
        who = alive(who, t)
    return finish(img, {"attack": attack, "heavy_attack": heavy, "hurt": hurt, "special": special}[clip](t, who, img))


def dimness(t: int) -> float:
    """The rite puts the room out, and gives the light back once the cuts have burnt."""
    return float(np.clip(t / 24, 0, 1) * (1 if t < HIT else max(0, 1 - (t - HIT - 7) / 32) if t > HIT + 7 else 1))


def export(sheet: dict) -> None:
    out = ROOT / "game/assets/characters/seris/pixel/seris_64/drawn"
    clips = sheet["facings"]["front_right"]
    for clip, length in {**LENGTHS, "run": RUN_DRAWINGS, "idle": IDLE_DRAWINGS}.items():
        clips["dark_" + clip] = []
        for t in range(length):
            name = "front_right_dark_%s_%d.png" % (clip, t)
            Image.fromarray(frame(clip, t)).save(out / name)
            clips["dark_" + clip].append("drawn/" + name)
        sheet["fps"]["dark_" + clip] = 60 if clip in LENGTHS else 30
    for clip, spans in IMPACT.items():
        sheet["impact"]["front_right"]["dark_" + clip] = [list(i) for i in spans]
    sheet["hits"].update(dark_shift=66, dark_attack=6, dark_heavy_attack=HEAVY_HIT, dark_special=HIT)
    sheet["dim"]["front_right"]["dark_special"] = [round(.55 * dimness(t), 3) for t in range(LENGTHS["special"])]


def main() -> None:
    args = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--"))
    play = []
    for clip in args.get("clip", "run,attack,heavy_attack,dodge,hurt,special,end").split(","):
        if clip == "run":
            play += [(clip, i % RUN_DRAWINGS, 30) for i in range(RUN_DRAWINGS * 3)]
            continue
        play += [("idle", i, 30) for i in range(0 if clip != "idle" else IDLE_DRAWINGS * 2)] or [("idle", i, 40) for i in range(0, 16, 2)]
        if clip in LENGTHS:
            slow = clip in ("attack", "dodge", "hurt", "end")          # short ones a little slower than 60 fps, to see them
            play += [(clip, t, 20 if slow else 30) for t in range(LENGTHS[clip]) if slow or t % 2 == 0 or t in (HIT + 3, HEAVY_HIT)]
    pics = []
    for clip, t, _ in play:
        whole = next((mode for at, n, mode in IMPACT.get(clip, []) if at <= t < at + n), None)
        dim = dimness(t) if clip == "special" else 0
        sky, ground = [tuple(int(c * (1 - .62 * dim)) for c in rgb) + (255,) for rgb in ((43, 46, 62), (52, 55, 74))]
        img = Image.new("RGBA", (W, H), sky)
        ImageDraw.Draw(img).rectangle((0, FLOOR - 30, W, H), fill=ground)
        pic = frame(clip, t)
        if whole is not None:
            img = rite.screen((W, H), (182, FLOOR) if clip == "heavy_attack" else (104, 78), whole == 1, 17 + whole)
        else:
            img.alpha_composite(Image.fromarray(rite.shadow_of(pic)))
        pic[..., 3] = np.where(pic[..., 3] > 0, 255, 0)
        s = t - {"heavy_attack": HEAVY_HIT + 2, "special": HIT + 7}.get(clip, 999)
        ox, oy = shake(s) if s >= 0 else (0, 0)
        for c in CUTS if clip == "special" else (6, 12) if clip == "attack" else ():
            if 0 <= t - c < 4:
                ox, oy = ((-2, 1), (2, -1), (-1, 0), (0, 0))[t - c]
        img.alpha_composite(Image.fromarray(np.roll(pic, (oy, ox), (0, 1))))
        pics.append(img.resize((W * 4, H * 4), Image.NEAREST).convert("RGB").quantize(80, dither=Image.Dither.NONE))
    pics[0].save(args["gif"], save_all=True, append_images=pics[1:], duration=[d for _, _, d in play], loop=0)


if __name__ == "__main__":
    main()
