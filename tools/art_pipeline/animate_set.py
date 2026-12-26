"""Animate the approved 64x64 Seris (tools/art_pipeline/seris_64_src) into the game's pixel set.

Her drawings are cut into head, hair, coat, arm and legs that only ever move by whole pixels, so every pixel stays
one the approved drawings contain. The scythe is turned in 3D (right, forward, up) and drawn per facing, and each
fast swing leaves one solid smear. Only the swinging arm, the smears and the special's ring are drawn here.

    python tools/art_pipeline/animate_set.py            # writes game/assets/characters/seris/pixel/seris_64
    python tools/art_pipeline/animate_set.py --sheet=/tmp/clips.png     # also a contact sheet to look at
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
SRC = Path(__file__).resolve().parent / "seris_64_src"
OUT = ROOT / "game/assets/characters/seris/pixel/seris_64"
W, H = 176, 96
FLOOR = 94                 # the lowest row a swing may reach; below it the game's floor would hide it
OX, OY = 56, 32            # the 64x64 body inside the weapon canvas
INK = (0x31, 0x0c, 0x13, 255)
SKIN = (0xf7, 0xbf, 0xad, 255)
RED, DARK_RED, GOLD = (0xbb, 0x2a, 0x3d, 255), (0x81, 0x26, 0x32, 255), (0xfb, 0xb6, 0x53, 255)
HAFT = (0x81, 0x26, 0x32, 255)
IVORY, MINT, TEAL, DEEP = (0xf9, 0xf2, 0xd9, 255), (0x98, 0xe9, 0xaf, 255), (0x5e, 0xd6, 0xa2, 255), (0x40, 0xc0, 0x92, 255)
CLEAR = (0, 0, 0, 0)
BIG_W, BIG_H, BIG_FLOOR, FEET_X = 240, 150, 128, 104    # the canvas of the drawn attacks, which holds these too

# Screen angle she faces (y down), clockwise. Her right hand is +90 from it.
YAW = {"front_right": 45, "front_left": 135, "back_left": 225, "back_right": 315}
TURN = ["front_right", "back_right", "back_left", "front_left"]    # one step = a quarter turn to her left

# Where each facing is cut. legs: (x0, x1, first row, x0 and x1 of the ankle rows above row 56).
CUTS = {
    "front_right": dict(legs=[(26, 33, 27, 32), (35, 46, 36, 41)], arm=(22, 25, 33, 41), shoulder=(28, 30), elbow=(43, 31)),
    "front_left": dict(legs=[(27, 36, 31, 36), (37, 44, 39, 43)], arm=(26, 29, 33, 41), shoulder=(31, 30), elbow=(45, 33)),
    "back_right": dict(legs=[(26, 34, 28, 33), (35, 45, 37, 41)], arm=(45, 50, 35, 41), shoulder=(45, 31), elbow=(29, 33)),
    "back_left": dict(legs=[(26, 36, 30, 35), (37, 45, 39, 44)], arm=(48, 53, 35, 41), shoulder=(47, 31), elbow=(28, 31)),
}
HAIR = {"front_right": (0, 27, 20, 33), "front_left": (43, 63, 18, 34), "back_right": (0, 34, 18, 35), "back_left": (45, 63, 18, 33)}


def load(name: str) -> np.ndarray:
    return np.array(Image.open(SRC / (name + ".png")).convert("RGBA"))


def shifted(img: np.ndarray, dx: int, dy: int) -> np.ndarray:
    out = np.zeros_like(img)
    h, w = img.shape[:2]
    out[max(0, dy):min(h, h + dy), max(0, dx):min(w, w + dx)] = img[max(0, -dy):min(h, h - dy), max(0, -dx):min(w, w - dx)]
    return out


def over(under: np.ndarray, top: np.ndarray) -> None:
    solid = top[..., 3] > 0
    under[solid] = top[solid]


def close_edge(img: np.ndarray, was: np.ndarray) -> None:
    """Pixels laid bare by a cut become outline."""
    solid = img[..., 3] > 0
    gone = was & ~solid
    near = np.zeros_like(gone)
    near[1:] |= gone[:-1]
    near[:-1] |= gone[1:]
    near[:, 1:] |= gone[:, :-1]
    near[:, :-1] |= gone[:, 1:]
    img[solid & near] = INK


# --- space: she stands at the origin, r = her right, f = forward, u = up. Returns screen x, y and depth to the viewer.
def screen(facing: str, r: float, f: float, u: float) -> tuple:
    a = math.radians(YAW[facing])
    gx = f * math.cos(a) - r * math.sin(a)
    gy = f * math.sin(a) + r * math.cos(a)
    return gx, gy * .5 - u * .87, gy


def sweep(angle: float, tilt: float = 0.) -> tuple:
    """Haft and blade directions of a level swing; angle 90 = her right, 0 = ahead, falling as she cuts."""
    t, k = math.radians(angle), math.radians(tilt)
    return (math.sin(t) * math.cos(k), math.cos(t) * math.cos(k), math.sin(k)), (-math.cos(t), math.sin(t), 0.)


def level(tilt: float):
    return lambda angle: sweep(angle, tilt)


def chop(angle: float) -> tuple:
    """The same for an overhead swing; angle 90 = straight up, 0 = ahead."""
    t = math.radians(angle)
    return (0.12, math.cos(t), math.sin(t)), (0., math.sin(t), -math.cos(t))


def carry(angle: float) -> tuple:
    """Over the shoulder, the blade hanging behind her."""
    t = math.radians(angle)
    return (.25, -math.cos(t), math.sin(t)), (0., -math.sin(t), -math.cos(t))


def rest(angle: float) -> tuple:
    """Held upright beside her, as in the approved drawings, the blade out to her right."""
    t = math.radians(angle)
    return (.1, math.cos(t), math.sin(t)), (1., 0., 0.)


# --- the body
def body(p: dict, facing: str, two_hands: bool) -> tuple:
    """The 64x64 body of a pose and the screen points of the right shoulder and the left elbow."""
    cut = CUTS[facing]
    hold = p["arm"] == "hold" and facing.startswith("front")
    src = load(facing + ("_hold_body" if hold else "_idle_body"))
    way = 1 if math.cos(math.radians(YAW[facing])) > 0 else -1

    legs = []
    for x0, x1, a0, a1 in cut["legs"]:
        part = np.zeros_like(src)
        part[56:, x0:x1 + 1] = src[56:, x0:x1 + 1]
        part[52:56, a0:a1 + 1] = src[52:56, a0:a1 + 1]
        src[56:, x0:x1 + 1] = 0
        src[53:56, a0:a1 + 1] = 0
        for y in range(44, 52):      # the shin goes on under the coat, for steps that lift it
            part[y] = part[53]
        legs.append(part)

    if p["arm"] == "swing":
        x0, x1, y0, y1 = cut["arm"]
        was = src[..., 3] > 0
        src[y0:y1 + 1, x0:x1 + 1] = 0
        if two_hands and facing == "back_left":     # the only facing where the left hand can be seen at rest
            src[34:43, 20:27] = 0
        close_edge(src, was)

    # Breathing: everything above the belt sinks into it.
    if p["breath"]:
        src[p["breath"]:32] = src[:32 - p["breath"]].copy()
        src[:p["breath"]] = 0
    # Hair and coat trail behind: each row slides a little more than the one above.
    x0, x1, y0, y1 = HAIR[facing]
    lock = np.zeros_like(src)
    lock[y0:y1 + 1, x0:x1 + 1] = src[y0:y1 + 1, x0:x1 + 1]
    bare = src.copy()
    bare[y0:y1 + 1, x0:x1 + 1] = 0
    slid = np.zeros_like(src)
    for y in range(y0, y1 + 1):
        slid[y] = shifted(lock[y:y + 1], way * round(p["hair"] * (y - y0) / (y1 - y0)), 0)[0]
    out = bare.copy()
    over(out, slid)
    for y in range(y0, y1 + 1):      # no holes between the moved lock and the body
        solid = np.flatnonzero(out[y, :, 3])
        for x in range(solid[0], solid[-1]) if len(solid) else ():
            if out[y, x, 3] == 0 and src[y, x, 3] and x0 <= x <= x1:
                out[y, x] = src[y, x]
    for y in range(39, 56):
        out[y] = shifted(out[y:y + 1], way * round(p["coat"] * (y - 38) / 15), 0)[0]
    # The head leads or lags the body.
    if p["head"]:
        neck = out.copy()
        neck[:20] = 0
        head = np.zeros_like(out)
        head[:20] = out[:20]
        neck[19:20] = out[19:20]
        over(neck, shifted(head, way * p["head"], 0))
        out = neck
    # Lean: whole rows slide, more towards the head.
    leaned = np.zeros_like(out)
    for y in range(64):
        leaned[y] = shifted(out[y:y + 1], way * round(p["lean"] * max(0, 52 - y) / 48), 0)[0]

    img = np.zeros_like(src)
    drop = p["crouch"]
    for part, (sx, sy) in zip(legs, p["legs"]):
        moved = shifted(part, way * sx, sy)
        moved[:45 + drop] = 0
        over(img, moved)
    over(img, shifted(leaned, 0, drop))
    img = shifted(img, way * p["dx"], p["dy"])
    joints = []
    for sx, sy in (cut["shoulder"], cut["elbow"]):
        joints.append((OX + sx + way * (p["dx"] + round(p["lean"] * (52 - sy) / 48)), OY + sy + drop + p["dy"] + p["breath"]))
    if p["streak"]:                  # body smear of a dash: ragged rows of her own colours trail behind
        for top in range(3, 58, 3):
            pull = (7, 12, 4, 9, 14, 6, 10)[top // 3 % 7] * p["streak"] // 16
            row = img[top + 1]
            solid = np.flatnonzero(row[:, 3])
            if len(solid) == 0:
                continue
            tail = solid[0] if way > 0 else solid[-1]
            color = next((row[tail + way * i] for i in range(1, 8) if tuple(row[tail + way * i]) != INK), INK)
            for y, n in ((top, pull - 2), (top + 1, pull)):
                for i in range(n):
                    x = tail - way * i
                    if 0 <= x < 64 and (i == 0 or img[y, x, 3] == 0):
                        img[y, x] = color
    return img, joints[0], joints[1]


# --- the scythe
class Weapon:
    """The 176x96 layer, with a depth for every pixel so that the body hides what is behind it."""

    def __init__(self):
        self.img = np.zeros((H, W, 4), np.uint8)
        self.depth = np.full((H, W), -1e9)

    def put(self, x: int, y: int, color: tuple, depth: float) -> None:
        if 0 <= x < W and 0 <= y < H:
            self.img[y, x] = color
            self.depth[y, x] = depth

    def outline(self) -> None:
        solid = self.img[..., 3] > 0
        for y, x in np.argwhere(solid):
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < H and 0 <= nx < W and not solid[ny, nx]:
                    self.put(nx, ny, INK, self.depth[y, x])


HEAD = None


def scythe(facing: str, grip: tuple, held: float, axis: tuple, blade: tuple, tint: bool = False, length: float = 1.) -> Weapon:
    """The scythe with its haft held `held` pixels below the blade's root, turned to any direction."""
    global HEAD
    if HEAD is None:
        src = load("scythe_1x")
        src[(src[..., :3] == INK[:3]).all(-1)] = 0      # its outline is drawn again after turning
        HEAD = src[:10, :30].copy()
        full = np.zeros((22, 30, 4), np.uint8)
        full[:10] = HEAD
        full[10:22, :14] = src[10:22, :14]
        HEAD = full
    layer = Weapon()
    ax, ay, az = screen(facing, *axis)
    bx, by, bz = screen(facing, *blade)
    gx, gy = grip
    for i in range(int(-(57 - held) * 2), int(held * 2)):     # haft
        t = i / 2 * length
        layer.put(round(gx + ax * t), round(gy + ay * t), TEAL if tint else HAFT, az * t)
        if not tint and abs(i / 2 - held + 28) < .3:
            layer.put(round(gx + ax * t), round(gy + ay * t), GOLD, az * t)
    det = ax * by - ay * bx
    if abs(det) < .12:                                        # edge-on: a sliver of blade
        for i in range(52):
            t, b = held - (i / 2) ** 2 / 45, i / 2
            layer.put(round(gx + (ax * t + bx * b) * length), round(gy + (ay * t + by * b) * length), TEAL if tint else IVORY, az * t + bz * b)
    else:
        for y in range(H):
            for x in range(W):
                hits, best = 0, {}
                for sy in (-.33, 0, .33):
                    for sx in (-.33, 0, .33):
                        px, py = (x + sx - gx) / length, (y + sy - gy) / length
                        a = (px * by - py * bx) / det
                        b = (ax * py - ay * px) / det
                        u, v = int(math.floor(26.5 - b)), int(math.floor(6.5 + held - a))
                        if 0 <= u < 30 and 0 <= v < 22 and HEAD[v, u, 3]:
                            hits += 1
                            c = tuple(int(q) for q in HEAD[v, u])
                            best[c] = best.get(c, 0) + 1
                if hits >= 4:
                    layer.put(x, y, TEAL if tint else max(best, key=best.get), az * a + bz * b)
    if not tint:
        layer.outline()
    return layer


def smear(layer: Weapon, facing: str, grip: tuple, path, a0: float, a1: float, reach: float, width: float, fade: bool = False) -> None:
    """One solid crescent from a0 (its thin tail) to a1 (at the blade): pale edge, then two teals."""
    total, count, depth = np.zeros((H, W)), np.zeros((H, W)), np.zeros((H, W))
    steps = 400
    for i in range(steps):
        k = i / steps
        x, y, z = screen(facing, *path(a0 + (a1 - a0) * k)[0])
        wide = width * math.sin(math.pi / 2 * k) ** .8 * (.45 if fade else 1.)
        for t in np.arange(reach - wide, reach, .3):
            px, py = round(grip[0] + x * t), round(grip[1] + y * t)
            if 0 <= px < W and 0 <= py < H:
                total[py, px] += (reach - t) / width
                count[py, px] += 1
                depth[py, px] = z * t
    for y, x in np.argwhere((count > 0) & (layer.img[..., 3] == 0)):
        d = total[y, x] / count[y, x]
        if fade:
            color = MINT if d < .2 else TEAL
        else:
            color = IVORY if d < .14 else MINT if d < .42 else TEAL if d < .8 else DEEP
        layer.put(x, y, color, depth[y, x])


def arm(shoulder: tuple, hand: tuple) -> np.ndarray:
    """The swinging arm: red sleeve, gold cuff, bare hand."""
    img = np.zeros((H, W, 4), np.uint8)
    dx, dy = hand[0] - shoulder[0], hand[1] - shoulder[1]
    n = max(2, int(max(abs(dx), abs(dy)) * 2))
    flat = abs(dx) >= abs(dy)
    for i in range(n + 1):
        k = i / n
        x, y = shoulder[0] + dx * k, shoulder[1] + dy * k + 1.5 * math.sin(math.pi * k)
        x, y = round(x), round(y)
        light, dark = (SKIN, SKIN) if k > .85 else (GOLD, GOLD) if k > .66 else (RED, DARK_RED)
        for o, c in ((-1, light), (0, light), (1, dark)):
            px, py = (x, y + o) if flat else (x + o, y)
            if 0 <= px < W and 0 <= py < H:
                img[py, px] = c
    solid = img[..., 3] > 0
    for y, x in np.argwhere(solid):
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < H and 0 <= nx < W and not solid[ny, nx]:
                img[ny, nx] = INK
    return img


# A closed hand seen from the back of the fingers: three fingers with a shadow under each, palm on the right.
GRIP = {   # at rest: how far the approved scythe moves out, where the hand closes on it, which side the arm is on
    "front_right": (0, (16, 40), 1), "front_left": (0, (20, 40), 1), "back_right": (2, (48, 39), -1), "back_left": (1, (51, 39), -1)}
FIST = [".kkkk.", "kLLLMk", "kDDDSk", "kLLLMk", "kDDDSk", "kLLMSk", ".kkkk."]
INKS = {"k": INK, "L": SKIN, "M": (0xe1, 0xa2, 0xa3, 255), "D": (0xca, 0x7f, 0x80, 255), "S": (0xae, 0x5f, 0x66, 255)}


def fist(layer: Weapon, x: int, y: int, axis: tuple, palm: int, depth: float) -> None:
    """Fingers closed round the haft at (x, y), square to it. palm: the side (1 or -1) the arm comes from."""
    for j, row in enumerate(FIST):
        for i, c in enumerate(row):
            if c == ".":
                continue
            u, v = (i - 2) * palm, j - 3            # u across the haft, v along it
            if abs(axis[1]) >= abs(axis[0]):
                layer.put(x + u, y + v, INKS[c], depth)
            else:
                layer.put(x + v, y + u, INKS[c], depth)


BASE = dict(turn=0, dx=0, dy=0, crouch=0, lean=0, breath=0, hair=0, coat=0, head=0, legs=((0, 0), (0, 0)), streak=0,
            arm="hold", weapon=None, held=36, reach=9, smear=None, ring=0., tint=False, length=1., sword=False)


def pose(**kw) -> dict:
    return {**BASE, **kw}


def draw(p: dict, facing: str) -> tuple:
    """(body 64x64, weapon 176x96) of a pose."""
    facing = TURN[(TURN.index(facing) + p["turn"]) % 4]
    way = 1 if math.cos(math.radians(YAW[facing])) > 0 else -1
    two_hands = p["weapon"] is not None and p["weapon"][0] not in (rest, carry)
    img, shoulder, elbow = body(p, facing, two_hands)
    full = np.zeros((H, W, 4), np.uint8)
    full[OY:OY + 64, OX:OX + 64] = img
    if p["weapon"] is None:                         # at rest: the approved drawing of the scythe (or sword)
        layer = Weapon()
        if p["sword"]:
            held = load(facing + "_idle_sword_full")
            bare = load(facing + "_idle_body")
            held[(held == bare).all(-1)] = 0
            layer.img[OY:OY + 64, OX:OX + 64] = held
            layer.depth[:] = 1.
        else:
            still = load(facing + ("_hold_scythe" if facing.startswith("front") else "_idle_scythe"))
            layer.img[:, OX - 40:OX + 104] = still       # those drawings have the body at x 40
            layer.depth[:] = -1.
            sx, sy, palm = GRIP[facing]
            layer.img = shifted(layer.img, sx, 0)
            fist(layer, OX + sy[0], OY + sy[1], (0, 1), palm, 1.)
        layer.img = shifted(layer.img, way * p["dx"], p["dy"])
    else:
        path, angle = p["weapon"]
        lift = 0
        while True:                                 # a cut stops with the head of the scythe on the floor
            axis, blade = path(angle + lift)
            x, y, z = screen(facing, *axis)
            out = 9 * screen(facing, 1., 0., 0.)[0] if path is rest else 0.
            hand = (shoulder[0] + round(x * p["reach"] + out), shoulder[1] + 3 + round(y * p["reach"]))
            if hand[1] + y * (p["held"] + 3) <= FLOOR or lift > 40:
                break
            lift += 2
        layer = scythe(facing, hand, p["held"], axis, blade, p["tint"], p["length"])
        if p["smear"]:
            path, a0, a1, width, fade = p["smear"]
            smear(layer, facing, hand, path, a0, a1 + lift, p["held"] + 5, width, fade)
        layer.depth[layer.depth > -1e8] += 1.
        holds = [(shoulder, hand, z)]
        if two_hands:                               # the left hand takes the haft wherever it can reach it
            spots = [(round(hand[0] + x * t), round(hand[1] + y * t), z) for t in (-8, 9, 12)]
            far = lambda q: math.hypot(q[0] - elbow[0], q[1] - elbow[1])
            spot = min(spots, key=far)
            if far(spot) < 20:
                holds.append((elbow, spot[:2], z))
        for start, end, near in holds:
            limb = arm(start, end)
            if near >= -.25:
                over(full, limb)
            else:
                over(limb, full)
                full = limb
        for start, end, near in holds:
            across = end[0] - start[0] if abs(y) >= abs(x) else end[1] - start[1]
            fist(layer, *end, (x, y), -1 if across > 0 else 1, 1. if near >= -.25 else -1.)
    layer.img[(layer.depth < 0) & (full[..., 3] > 0)] = 0
    if p["ring"]:                                   # the special: a ring of light with seven motes around her
        cx, cy, rad = OX + 34, OY + 47, 34 * p["ring"]
        for i in range(400):
            a = math.tau * i / 400
            for w, c in ((0, MINT), (1, TEAL)):
                x, y = round(cx + (rad - w) * math.cos(a)), round(cy + (rad - w) * math.sin(a) * .4)
                if math.sin(a) > 0 or full[y, x, 3] == 0:
                    layer.img[y, x] = c
        for i in range(7):
            a = math.tau * (i / 7 + .04)
            x, y = round(cx + rad * math.cos(a)), round(cy + rad * math.sin(a) * .4 - 20 * p["ring"] ** 2)
            for ox, oy, c in ((0, 0, IVORY), (1, 0, IVORY), (0, 1, MINT), (1, 1, MINT), (0, -1, TEAL), (1, 2, TEAL)):
                if math.sin(a) > 0 or full[y + oy, x + ox, 3] == 0:
                    layer.img[y + oy, x + ox] = c
    return full[OY:OY + 64, OX:OX + 64], layer.img


# --- the clips: (ticks at 60 per second, pose)
def clips() -> dict:
    idle = [(1, pose(breath=b, hair=h, coat=c)) for b, h, c in
            ((0, 0, 0), (0, -1, 0), (1, -1, -1), (1, -2, -1), (1, -1, -1), (1, 0, 0), (0, 1, 0), (0, 0, 0))]
    run = []
    strides = [((4, 0), (-4, -2)), ((2, 0), (-3, -4)), ((0, 0), (1, -4)), ((-2, 0), (4, -3)),
               ((-4, -2), (4, 0)), ((-3, -4), (2, 0)), ((1, -4), (0, 0)), ((4, -3), (-2, 0))]
    for i, legs in enumerate(strides):
        up = (0, 1, -1, -1)[i % 4]
        run.append((1, pose(arm="swing", legs=legs, crouch=max(0, up), dy=min(0, up), lean=5, hair=-3 - (i % 4 == 2), coat=(-3, -2, -4, -4)[i % 4],
                            weapon=(carry, 38 + (0, -3, 2, 3)[i % 4]), held=30, reach=6)))
    wide = ((3, 0), (-3, 0))
    attack = [
        (3, pose(arm="swing", weapon=(level(20), 75), lean=-2, crouch=1, hair=1, coat=1, held=42)),
        (3, pose(arm="swing", weapon=(level(15), 120), lean=-4, crouch=3, hair=2, coat=2, legs=wide, held=46)),
        (2, pose(arm="swing", weapon=(level(12), 5), lean=5, dx=4, crouch=3, hair=-3, coat=-3, legs=wide, held=48, smear=(level(12), 125, -8, 24, False))),
        (2, pose(arm="swing", weapon=(level(12), -60), lean=6, dx=5, crouch=3, hair=-3, coat=-3, legs=wide, held=48, smear=(level(12), 60, -72, 20, False))),
        (2, pose(arm="swing", weapon=(level(12), -80), lean=5, dx=5, crouch=3, hair=-1, coat=-1, legs=wide, held=46, smear=(level(12), 0, -88, 17, True))),
        (4, pose(arm="swing", weapon=(level(12), -85), lean=4, dx=4, crouch=2, hair=2, coat=2, legs=wide, held=44)),
        (3, pose(arm="swing", weapon=(level(40), -30), lean=2, dx=2, crouch=1, hair=1, coat=1, held=40)),
        (3, pose(arm="swing", weapon=(rest, 80), hair=0, held=36, reach=7)),
    ]
    heavy = [
        (4, pose(arm="swing", weapon=(chop, 70), crouch=2, lean=1, held=40)),
        (5, pose(arm="swing", weapon=(chop, 105), dy=-1, lean=-2, hair=1, coat=1, held=44)),
        (8, pose(arm="swing", weapon=(chop, 140), crouch=2, lean=-4, hair=2, coat=2, legs=wide, held=46)),
        (6, pose(arm="swing", weapon=(chop, 148), crouch=4, lean=-5, hair=2, coat=2, legs=wide, held=46)),
        (2, pose(arm="swing", weapon=(chop, 125), dy=-2, lean=0, dx=3, hair=-2, coat=-2, legs=wide, held=48, smear=(chop, 165, 122, 18, False))),
        (3, pose(arm="swing", weapon=(chop, 25), crouch=3, lean=7, dx=6, hair=-4, coat=-4, legs=((4, 0), (-4, 0)), held=50, smear=(chop, 160, 14, 28, False))),
        (3, pose(arm="swing", weapon=(chop, -14), crouch=5, lean=9, dx=7, hair=-4, coat=-4, legs=((4, 0), (-4, 0)), held=50, smear=(chop, 105, -20, 24, False))),
        (2, pose(arm="swing", weapon=(chop, -20), crouch=5, lean=9, dx=7, hair=-2, coat=-2, legs=((4, 0), (-4, 0)), held=50, smear=(chop, 50, -24, 20, True))),
        (5, pose(arm="swing", weapon=(chop, -20), crouch=5, lean=8, dx=7, hair=3, coat=3, legs=((4, 0), (-4, 0)), held=50)),
        (4, pose(arm="swing", weapon=(chop, -18), crouch=4, lean=8, dx=7, hair=1, coat=1, legs=((4, 0), (-4, 0)), held=50)),
        (3, pose(arm="swing", weapon=(chop, 10), crouch=3, lean=5, dx=5, hair=-1, coat=-1, legs=wide, held=46)),
        (3, pose(arm="swing", weapon=(chop, 45), crouch=2, lean=3, dx=3, held=42)),
        (3, pose(arm="swing", weapon=(rest, 78), crouch=1, dx=1, held=38, reach=7)),
    ]
    dodge = [
        (2, pose(arm="swing", weapon=(carry, 30), crouch=4, lean=5, hair=-1, coat=-1, held=30, reach=6)),
        (3, pose(arm="swing", weapon=(carry, 8), crouch=4, lean=11, dx=4, hair=-5, coat=-5, legs=((5, -1), (-6, -2)), streak=16, held=30, reach=6)),
        (3, pose(arm="swing", weapon=(carry, 5), crouch=5, lean=12, dx=5, hair=-5, coat=-5, legs=((6, 0), (-6, -3)), streak=10, held=30, reach=6)),
        (2, pose(arm="swing", weapon=(carry, 20), crouch=5, lean=7, dx=3, hair=-2, coat=-2, legs=wide, held=30, reach=6)),
        (2, pose(arm="swing", weapon=(rest, 105), crouch=2, lean=2, dx=1, hair=2, coat=2, held=32, reach=7)),
    ]
    hurt = [
        (3, pose(arm="swing", weapon=(chop, 50), lean=-8, dx=-3, crouch=1, head=-2, hair=4, coat=4, legs=((3, -1), (-2, 0)), held=36, reach=8)),
        (5, pose(arm="swing", weapon=(chop, 40), lean=-10, dx=-5, crouch=3, head=-2, hair=3, coat=3, legs=((3, 0), (-3, 0)), held=36, reach=8)),
        (6, pose(arm="swing", weapon=(chop, 48), lean=-5, dx=-5, crouch=4, head=1, hair=-1, coat=-1, legs=((3, 0), (-3, 0)), held=36, reach=8)),
        (5, pose(arm="swing", weapon=(chop, 62), lean=-1, dx=-3, crouch=3, head=1, hair=-1, held=36, reach=7)),
        (5, pose(arm="swing", weapon=(rest, 78), dx=-1, crouch=1, held=36, reach=7)),
    ]
    special = [
        (6, pose(arm="swing", weapon=(rest, 75), crouch=2, held=36)),
        (6, pose(arm="swing", weapon=(rest, 90), crouch=3, coat=1, held=34)),
        (6, pose(arm="swing", weapon=(rest, 90), dy=-1, hair=1, coat=1, held=28, ring=.35)),
        (6, pose(arm="swing", weapon=(rest, 90), dy=-1, hair=2, coat=2, held=28, ring=.6)),
        (6, pose(arm="swing", weapon=(rest, 92), dy=-1, hair=-1, coat=-1, held=28, ring=.8)),
        (6, pose(arm="swing", weapon=(rest, 90), dy=-2, hair=2, coat=3, held=28, ring=1.)),
        (6, pose(arm="swing", weapon=(level(12), 115), crouch=4, lean=-4, hair=2, coat=2, legs=wide, held=46, ring=1.)),
    ]
    for lap in range(2):
        for q in range(4):
            special.append((3 if lap == 0 else 2, pose(arm="swing", turn=q, weapon=(level(12), 20), crouch=2, lean=3, hair=-4, coat=-4, legs=wide, held=48,
                            ring=1. if lap == 0 and q < 2 else 0., smear=(level(12), 195 if lap or q else 125, 8, 26, False))))
    special += [
        (2, pose(arm="swing", weapon=(level(12), -60), crouch=4, lean=5, dx=3, hair=-3, coat=-3, legs=wide, held=48, smear=(level(12), 60, -72, 20, False))),
        (2, pose(arm="swing", weapon=(level(12), -85), crouch=5, lean=5, dx=4, hair=-1, coat=-1, legs=wide, held=46, smear=(level(12), 0, -92, 17, True))),
        (12, pose(arm="swing", weapon=(level(12), -90), crouch=5, lean=4, dx=4, hair=3, coat=3, legs=wide, held=46)),
        (6, pose(arm="swing", weapon=(level(30), -60), crouch=3, lean=3, dx=2, hair=1, coat=1, held=42)),
        (6, pose(arm="swing", weapon=(rest, 80), crouch=1, held=36, reach=7)),
    ]
    up = (rest, 90)
    form = [
        (5, pose(arm="swing", weapon=up, held=34, crouch=1)),
        (4, pose(arm="swing", weapon=up, held=34, tint=True, hair=1)),
        (4, pose(arm="swing", weapon=up, held=34, tint=True, length=.6, hair=2, coat=1)),
        (3, pose(arm="swing", weapon=up, held=34, tint=True, length=.35, hair=1, coat=1)),
        (22, pose(arm="idle", sword=True)),
        (4, pose(arm="swing", weapon=up, held=34, tint=True, length=.35, hair=1)),
        (4, pose(arm="swing", weapon=up, held=34, tint=True, length=.7, hair=2, coat=2, dy=-1)),
        (4, pose(arm="swing", weapon=up, held=34, tint=True, hair=3, coat=3, dy=-1)),
        (10, pose(arm="swing", weapon=up, held=34, hair=1, coat=1)),
    ]
    return dict(idle=idle, run=run, attack=attack, heavy_attack=heavy, dodge=dodge, hurt=hurt, special=special, form_shift=form)


LOOPS = {"idle": 5, "run": 32}      # drawings per second; one-shots hold each drawing for its ticks
HITS = {"attack": 6, "heavy_attack": 25, "special": 77}


def main() -> None:
    allclips = clips()
    for layer in ("body", "weapon"):
        (OUT / layer).mkdir(parents=True, exist_ok=True)
    sheet = {"source": "approved 64x64 drawings in tools/art_pipeline/seris_64_src, animated by tools/art_pipeline/animate_set.py",
             "fps": {c: LOOPS.get(c, 60) for c in allclips}, "pixel_height": 60, "canvas": [BIG_W, BIG_H],
             "pivot": [FEET_X, BIG_FLOOR + 1], "layers": {"body": [FEET_X - 35, BIG_FLOOR - 62], "weapon": [FEET_X - 35 - OX, BIG_FLOOR - 62 - OY]},
             "hits": HITS, "facings": {}}
    look = {}
    for facing in CUTS:
        sheet["facings"][facing] = {}
        for clip, frames in allclips.items():
            files = []
            for i, (ticks, p) in enumerate(frames):
                name = "%s_%s_%d.png" % (facing, clip, i)
                b, w = draw(p, facing)
                Image.fromarray(b).save(OUT / "body" / name)
                Image.fromarray(w).save(OUT / "weapon" / name)
                files += [name] * ticks
                look.setdefault(clip, {}).setdefault(facing, []).append((b, w))
            if clip == "run":                       # cut out at 16 a second, half the drawn one's
                files = [f for f in files for _ in range(2)]
            if clip == "special":                   # cut out for 90 ticks with the hit at 42; the drawn one takes 120
                files = [files[int(t * 42 / 77) if t < 77 else 42 + int((t - 77) * 48 / 43)] for t in range(120)]
            sheet["facings"][facing][clip] = files
    import heavy_attack                             # drawn clips replace the cut-out ones, facing by facing
    heavy_attack.export(sheet)
    import special_attack
    special_attack.export(sheet)
    import moves
    moves.export(sheet)
    import transform
    transform.export(sheet)
    import dark_moves
    dark_moves.export(sheet)
    import heavy_back
    heavy_back.export(sheet)
    # Cut-out clips that look worse than the drawn right-hand clip turned over, which the game shows until these are drawn.
    sheet["turned_over"] = {facing: ["idle", "heavy_attack"] for facing in ("front_left", "back_left")}
    (OUT / "sheet.json").write_text(json.dumps(sheet, indent=1) + "\n")
    for arg in sys.argv[1:]:
        if arg.startswith("--sheet="):
            contact(look, arg.split("=", 1)[1])
        if arg.startswith("--gif="):
            film(look, allclips, arg.split("=", 1)[1])


def contact(look: dict, path: str) -> None:
    """One picture per clip: a row for each facing, every drawing in order."""
    for clip, rows in look.items():
        n = max(len(r) for r in rows.values())
        img = Image.new("RGBA", (n * W, 4 * H), (74, 76, 92, 255))
        for j, frames in enumerate(rows.values()):
            for i, (b, w) in enumerate(frames):
                img.alpha_composite(Image.fromarray(b), (i * W + OX, j * H + OY))
                img.alpha_composite(Image.fromarray(w), (i * W, j * H))
                ImageDraw.Draw(img).line([(i * W, j * H), (i * W, j * H + H)], fill=(100, 102, 120, 255))
        img.convert("RGB").save(path.replace(".png", "_%s.png" % clip))


def film(look: dict, allclips: dict, path: str) -> None:
    """Every clip in order, four facings at once, at the game's speed, 3x."""
    order = [("idle", 2), ("run", 4), ("attack", 2), ("heavy_attack", 1), ("dodge", 1), ("hurt", 1), ("special", 1), ("form_shift", 1)]
    pics, times = [], []
    for clip, laps in order:
        for i, (ticks, _p) in list(enumerate(allclips[clip])) * laps:
            img = Image.new("RGBA", (2 * W, 2 * H + 10), (74, 76, 92, 255))
            for j, frames in enumerate(look[clip].values()):
                at = (j % 2 * W, j // 2 * (H + 5) + 5)
                img.alpha_composite(Image.fromarray(frames[i][0]), (at[0] + OX, at[1] + OY))
                img.alpha_composite(Image.fromarray(frames[i][1]), at)
            img = img.resize((img.width * 3, img.height * 3), Image.NEAREST)
            ImageDraw.Draw(img).text((8, 4), clip.replace("_", " "), fill=(255, 255, 255, 255), font=ImageFont.load_default(20))
            pics.append(img.convert("RGB").quantize(64, dither=Image.Dither.NONE))
            times.append(round(1000 / LOOPS[clip] if clip in LOOPS else ticks * 1000 / 60))
    pics[0].save(path, save_all=True, append_images=pics[1:], duration=times, loop=0)


if __name__ == "__main__":
    main()
