"""Small pixel-art sprites of Seris, rendered from the slim version of the low-poly model.

Target look (Keanu's reference, 2026-12-25): a sprite about 54 px tall, few flat colours, dark body with a strong
silhouette, small bright accents, and swings drawn as one solid smear in two or three tones.
Each frame is rasterised at 5x, then every pixel takes the colour that covers most of it (accents count extra),
so there is no anti-aliasing and no colour outside the palette. Attack smears are swept from the blade.
The body is a 64x64 frame; the weapon and its smear are a second, larger layer drawn over it.

Usage: python tools/art_pipeline/pixel_render.py [--out game/assets/characters/seris/pixel/seris_small]
"""
import argparse
import json
import shutil
from math import cos, pi, radians, sin
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from PIL import Image

import lowpoly_model as model

OVERRIDES = Path(__file__).parent / "overrides" / "seris_small"
PIXEL_HEIGHT = 54
SS = 5                      # samples per pixel side
BODY = 64                   # every body frame is 64x64 (Keanu, 2026-12-25)
CANVAS = (144, 96)          # the weapon layer: scythe and smears reach far outside the body frame
BODY_AT = ((CANVAS[0] - BODY) // 2, CANVAS[1] - BODY)
PITCH = radians(14)         # low camera, like the approved sprites; the card in game undoes the real tilt
FACINGS = {"front_right": 48, "front_left": -48, "back_right": 132, "back_left": -132}
FPS = {"idle": 4, "run": 40 / 3}
# Drawings of each one-shot clip: (game tick it starts on, second of the clip it shows). Poses are held, and the
# fast part gets two to four smear drawings of 2-3 ticks each.
DRAWINGS = {
    "heavy_attack": [(0, .05), (6, .13), (11, .22), (15, .33), (22, .405), (25, .455), (28, .49), (32, .535), (41, .66), (46, .76)],
    "attack": [(0, .02), (3, .06), (5, .105), (7, .135), (9, .165), (12, .21), (17, .30)],
    "dodge": [(0, .01), (2, .05), (5, .09), (8, .14), (10, .19)],
    "hurt": [(0, .01), (3, .06), (9, .13), (14, .22), (19, .32)],
    "special": [(0, .04), (4, .11), (9, .22), (18, .42), (28, .50), (33, .58), (38, .66), (42, .725), (44, .76), (46, .795),
                (49, .83), (52, .87), (57, .98), (68, 1.12), (76, 1.28), (83, 1.42)],
    "form_shift": [(0, .04), (6, .15), (12, .20), (14, .235), (17, .30), (24, .50), (42, .74), (45, .80), (52, .92)],
}
# Body smear of the clips without a blade smear: (second, metres the trailing side is pulled out).
STRETCH = {"dodge": [(0, .10), (.03, .62), (.09, .50), (.15, .12), (.2, 0)], "hurt": [(0, .30), (.05, .10), (.1, 0)]}

RAMPS = {  # dark, base, light
    "hair": ("5C4A60", "A893A3", "E9DEDD"), "coat": ("26101F", "5A1930", "9C2C42"), "ivory": ("8C7168", "D3BBA2", "F0E2CA"),
    "skin": ("B4695F", "EDB795", "FAD7B8"), "gold": ("7A431E", "D08A32", "FFD36B"), "dark": ("1A1320", "35293D", "57475F"),
    "steel": ("565A6E", "A3A9BA", "F2F1EC"), "soul": ("17706F", "45DCC6", "DDFFF5"),
}
MATERIAL = {"Ash": "hair", "Curl": "hair", "Silk": "hair", "Wine": "coat", "Velvet": "coat", "Lining": "coat", "Edge": "coat", "Braid": "coat",
            "Ivory": "ivory", "Rope": "ivory", "Skin": "skin", "Face": "skin", "Brass": "gold", "Amber": "gold",
            "Iron": "dark", "Pants": "dark", "Hide": "dark", "Belt": "dark", "Steel": "steel", "EdgeLight": "steel", "Enamel": "soul"}
WEIGHT = {"gold": 1.5, "soul": 2.2, "steel": 1.5, "skin": 1.25}
GROUPS = list(RAMPS)
COLORS = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for g in GROUPS for h in RAMPS[g]], np.uint8)
COLOR_W = np.array([WEIGHT.get(g, 1.0) for g in GROUPS for _ in range(3)])
EYE = np.array([[0, -.094, 1.552]])  # between the eyes
FACE = ("HHHHhHH.",  # looking right; mirrored when she looks left
        "HHhHHhHh",
        "HhSHhSSh",
        "HhSSSSS.",
        "HhKSSKS.",
        "HhBSSBS.",
        "HhsSSSs.",
        "Hh.sSs..",
        "hh......",
        ".h......")
FACE_INK = {"h": (0xA8, 0x93, 0xA3), "H": (0xE9, 0xDE, 0xDD), "s": (0xED, 0xB7, 0x95), "S": (0xFA, 0xD7, 0xB8),
            "K": (0x1A, 0x13, 0x20), "B": (0xB0, 0x5C, 0x1C)}
SMEAR_WIDTH = {"heavy_attack": 17, "special": 13, "attack": 11}  # pixels

M: dict = {}


def quat(q) -> np.ndarray:
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def bones(clip: str, t: float) -> dict:
    """World matrix (3x3, offset) of every joint, glTF axes."""
    rot, hip = model.pose(clip, t)
    scale = model.weapon_scale(clip, t)
    out: dict = {}
    for k, (parent, _) in model.BONES.items():
        at = model.to_gltf(M["joint"][k])
        r = quat(rot[k]) if k in rot else np.eye(3)
        r = r * scale.get(k, 1.0)
        if parent is None:
            out[k] = (r, at + np.array(hip))
        else:
            pr, po = out[parent]
            out[k] = (pr @ r, po + pr @ (at - model.to_gltf(M["joint"][parent])))
    return out


def view(p: np.ndarray, yaw: float) -> np.ndarray:
    """World to canvas samples: x, y (down), depth towards the camera. Feet stand on the bottom edge."""
    c, s = cos(yaw), sin(yaw)
    x, z = p[..., 0] * c + p[..., 2] * s, -p[..., 0] * s + p[..., 2] * c
    k = PIXEL_HEIGHT / model.HEIGHT * SS / cos(PITCH)
    up = p[..., 1] * cos(PITCH) - z * sin(PITCH)
    return np.stack([CANVAS[0] * SS / 2 + x * k, (CANVAS[1] - 3) * SS - up * k * .97, z * cos(PITCH) + p[..., 1] * sin(PITCH)], -1)


def raster(zbuf: np.ndarray, ids: np.ndarray, tri: np.ndarray, color: int) -> None:
    lo = np.maximum(np.floor(tri[:, :2].min(0)).astype(int), 0)
    hi = np.minimum(np.ceil(tri[:, :2].max(0)).astype(int) + 1, [zbuf.shape[1], zbuf.shape[0]])
    if (hi <= lo).any():
        return
    (x0, y0, d0), (x1, y1, d1), (x2, y2, d2) = tri
    area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
    if abs(area) < 1e-6:
        return
    X = np.arange(lo[0], hi[0]) + .5
    Y = (np.arange(lo[1], hi[1]) + .5)[:, None]
    a = ((x1 - X) * (y2 - Y) - (x2 - X) * (y1 - Y)) / area
    b = ((x2 - X) * (y0 - Y) - (x0 - X) * (y2 - Y)) / area
    c = 1 - a - b
    d = a * d0 + b * d1 + c * d2
    win = (slice(lo[1], hi[1]), slice(lo[0], hi[0]))
    hit = (a >= 0) & (b >= 0) & (c >= 0) & (d > zbuf[win])
    zbuf[win][hit] = d[hit]
    ids[win][hit] = color


def tone(group: str, n: np.ndarray) -> int:
    """Two flat tones, with a third only on faces that look straight at the light (top left, towards the camera)."""
    light = n @ np.array([-.42, .74, .52])
    if group in ("coat", "dark"):
        return 2 if light > .80 else 1 if light > .12 else 0
    return 2 if light > .38 else 1 if light > -.30 else 0


def smear(clip: str, sec: float, yaw: float) -> list:
    """One solid crescent on screen: the path of the blade tip, thick at the blade and pointed at the tail."""
    first, last, _, tip = model.SMEARS[clip]
    start = first + .008
    end = min(sec, last + .01)
    tail = max(0.0, (sec - last + .005) / .085)    # after the swing the tail catches up with the blade
    start += (end - start) * min(tail, .97)
    if sec < start + .008 or tail >= 1:
        return []
    steps = 48
    path, hub = [], []
    for i in range(steps + 1):
        b = bones(clip, (start + (end - start) * i / steps) / model.CLIPS[clip])
        path.append(b[tip][1])
        hub.append(b["chest"][1])
    path = view(np.array(path), yaw)
    # A short hook at the very end, where the blade turns away from the camera, would fold the crescent: hold the tip.
    step = np.abs(np.diff(path[:, 0]))
    far = int(np.abs(path[:, 0] - path[0, 0]).argmax())
    if clip == "heavy_attack" and step[far:].sum() < .45 * step.sum() and path[-1, 2] < path[far, 2]:
        path[far:] = path[far]
        hub[far:] = [hub[far]] * (steps + 1 - far)
    if clip == "heavy_attack":
        # A flat swing is bowed down so the arc reads from a low camera. Seen edge-on it gets a deeper bowl that comes
        # back up to the scythe's head.
        gone = np.append(0, np.cumsum(np.linalg.norm(np.diff(path[:, :2], axis=0), axis=1)))
        gone /= max(gone[-1], 1e-9)
        flat = path[-1, 0] == path[:, 0].max()
        bow = np.sin(gone * pi) if flat else np.sin(np.minimum(gone * 1.4, 1) * pi / 2)
        room = ((CANVAS[1] - 2) * SS - path[:, 1])[bow > .3] / bow[bow > .3]
        path[:, 1] += bow * np.clip(room.min(), 0, (16 if flat else 8) * SS)  # never below the ground
    inward = view(np.array(hub), yaw)[:, :2] - path[:, :2]
    inward /= np.maximum(np.linalg.norm(inward, axis=1, keepdims=True), 1e-9)
    f = np.linspace(0, 1, steps + 1)[:, None]
    width = SMEAR_WIDTH[clip] * SS * (1 - .75 * tail) * np.sin(np.minimum(f * 1.15, 1) * pi / 2) ** .8
    soul, tris = GROUPS.index("soul") * 3, []
    for lo, hi, color in ((0, .30, soul + 2), (.30, .74, soul + 1), (.74, 1, soul)):  # pale edge, body, dark inside
        rim, core = path.copy(), path.copy()
        rim[:, :2] += inward * width * lo
        core[:, :2] += inward * width * hi
        for i in range(steps):
            tris += [(np.array([rim[i], rim[i + 1], core[i + 1]]), color), (np.array([rim[i], core[i + 1], core[i]]), color)]
    return tris


def stretch(p: np.ndarray, amount: float, way: int) -> np.ndarray:
    """Body smear: whatever trails the motion is pulled out in ragged horizontal streaks."""
    bands = np.random.default_rng(5).uniform(.25, 1.0, 40)
    back = np.clip((.12 - way * p[:, 2]) / .30, 0, 1)
    out = p.copy()
    out[:, 2] -= way * amount * back * bands[np.clip((p[:, 1] / .055).astype(int), 0, 39)]
    return out


def pixels(ids: np.ndarray, zbuf: np.ndarray, cover: float = .42) -> tuple:
    """Samples to final pixels: the RGBA drawing and the depth of each pixel."""
    h, w = CANVAS[1], CANVAS[0]
    cells = ids.reshape(h, SS, w, SS).transpose(0, 2, 1, 3).reshape(h, w, SS * SS)
    depth = zbuf.reshape(h, SS, w, SS).transpose(0, 2, 1, 3).reshape(h, w, SS * SS)
    votes = np.stack([(cells == k).sum(-1) * COLOR_W[k] for k in range(len(COLORS))], -1)
    pick = votes.argmax(-1)
    solid = (cells >= 0).sum(-1) >= SS * SS * cover
    near = np.where(solid, np.where(cells >= 0, depth, -9).max(-1), -9)
    # Inner contour: a pixel just behind a clearly nearer neighbour drops one tone, so limbs separate from the coat.
    front = np.full_like(near, -9)
    for axis, step in ((0, 1), (0, -1), (1, 1), (1, -1)):
        front = np.maximum(front, np.roll(near, step, axis))
    behind = solid & (front - near > .13)
    pick = np.where(behind & (pick % 3 > 0), pick - 1, pick)
    # Remove lone pixels: a pixel whose colour no neighbour shares takes the most common neighbour colour.
    ramp = pick // 3
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if not solid[y, x]:
                continue
            around = [pick[j, i] for j in (y - 1, y, y + 1) for i in (x - 1, x, x + 1) if (j, i) != (y, x) and solid[j, i]]
            if len(around) < 2:
                solid[y, x] = False
            elif pick[y, x] not in around and GROUPS[ramp[y, x]] not in ("gold", "soul"):
                pick[y, x] = max(set(around), key=around.count)
    for y, x in specks(solid):
        solid[y, x] = False
    img = np.zeros((h, w, 4), np.uint8)
    img[solid, :3] = COLORS[pick[solid]]
    img[solid, 3] = 255
    return img, near


def outline(img: np.ndarray) -> None:
    """One dark pixel around the silhouette, so she reads on any floor."""
    on = img[..., 3] > 0
    ring = np.zeros_like(on)
    for axis, step in ((0, 1), (0, -1), (1, 1), (1, -1)):
        ring |= np.roll(on, step, axis)
    img[ring & ~on] = (*COLORS[GROUPS.index("dark") * 3], 255)


def specks(solid: np.ndarray) -> list:
    """Pixels of islands of three pixels or fewer."""
    left, out = set(zip(*(k.tolist() for k in np.nonzero(solid)))), []
    while left:
        todo, island = [left.pop()], []
        while todo:
            y, x = todo.pop()
            island.append((y, x))
            for at in [(y + j, x + i) for j in (-1, 0, 1) for i in (-1, 0, 1)]:
                if at in left:
                    left.remove(at)
                    todo.append(at)
        out += island if len(island) <= 3 else []
    return out


def draw(job: tuple) -> tuple:
    facing, clip, name, t = job
    yaw = radians(FACINGS[facing])
    world = bones(clip, t)
    pos, nor = model.to_gltf(M["pos"]), model.to_gltf(M["nor"])
    skinned, normal = np.zeros_like(pos), np.zeros_like(nor)
    for i, k in enumerate(M["names"]):
        w = (M["wgt"] * (M["jnt"] == i)).sum(1)
        on = w > 0
        r, o = world[k]
        skinned[on] += w[on, None] * ((pos[on] - model.to_gltf(M["joint"][k])) @ r.T + o)
        normal[on] += w[on, None] * (nor[on] @ r.T)
    if clip in STRETCH:
        amount = float(np.interp(t * model.CLIPS[clip], *zip(*STRETCH[clip])))
        held = np.isin(M["jnt"][:, 0], [M["names"].index(k) for k in ("sword", "scythe")])
        skinned = np.where(held[:, None], skinned, stretch(skinned, amount, 1 if clip == "dodge" else -1))
    pts = view(skinned, yaw).reshape(-1, 3, 3)
    c, s, cp, sp = cos(yaw), sin(yaw), cos(PITCH), sin(PITCH)
    vn = normal[::3] @ np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]).T
    vn = vn @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]]).T
    vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)
    vn *= np.where(vn[:, 2:] < 0, -1, 1)  # cloth is two-sided: light the side we see
    armed = np.isin(M["jnt"][::3, 0], [M["names"].index(k) for k in ("sword", "scythe")])
    # Crouches sink the hips without bending the knees: lift the whole drawing so the lowest foot stays on the ground.
    sunk = max(0.0, pts[~armed][..., 1].max() - (CANVAS[1] - 1) * SS)
    pts = pts - [0, sunk, 0]
    zbuf = np.full((CANVAS[1] * SS, CANVAS[0] * SS), -1e9)
    ids = np.full(zbuf.shape, -1)
    colors = [GROUPS.index(g) * 3 + tone(g, n) for n, g in zip(vn, M["groups"])]
    # The far leg is one flat dark tone and the near one is lighter, so the two never merge.
    legs = {k: np.isin(M["jnt"][::3, 0], [i for i, n in enumerate(M["names"]) if n in ("thigh_" + k, "shin_" + k, "foot_" + k)])
            for k in "lr"}
    far = min("lr", key=lambda k: pts[legs[k]][..., 2].mean())
    for i in np.flatnonzero(legs["l"] | legs["r"]):
        if GROUPS[colors[i] // 3] == "dark":
            colors[i] = GROUPS.index("dark") * 3 + (0 if legs[far][i] else max(1, colors[i] % 3))
    for i in np.flatnonzero(~armed):
        raster(zbuf, ids, pts[i], colors[i])
    body, near = pixels(ids, zbuf)
    bare = zbuf.copy()
    for i in np.flatnonzero(armed):
        raster(zbuf, ids, pts[i], colors[i])
    if clip in model.SMEARS:
        for tri, color in smear(clip, t * model.CLIPS[clip], yaw):
            raster(zbuf, ids, tri - [0, sunk, 0], color)
    # The weapon layer holds only what is visible, so drawing it over the body is always right.
    ids[zbuf <= bare] = -1
    weapon, _ = pixels(ids, zbuf, .30)
    outline(body)
    # The face is drawn by hand: a head this small has no room for what a render gives.
    r, o = world["head"]
    look = r @ np.array([0, 0, 1.0])
    if -sin(yaw) * look[0] + cos(yaw) * look[2] > 0:
        ex, ey, ed = (view(r @ (M["eye"] - model.to_gltf(M["joint"]["head"])) + o, yaw) - [0, sunk, 0]) / [SS, SS, 1]
        side = 1 if cos(yaw) * look[0] + sin(yaw) * look[2] >= 0 else -1
        x, y = int(ex), int(ey)
        if near[y, x] - ed < .20:
            for j, row in enumerate(FACE):
                for i, k in enumerate(row):
                    if k != ".":
                        body[y + j - 4, x + (i - 4) * side] = (*FACE_INK[k], 255)
    x, y = BODY_AT
    window = body[y:y + BODY, x:x + BODY]
    if (window[..., 3] > 0).sum() != (body[..., 3] > 0).sum():
        raise ValueError("%s does not fit in %dx%d" % (name, BODY, BODY))
    return name, window, weapon


def load() -> None:
    M.update(model.build("slim"))
    M["groups"] = [MATERIAL[m] for m in M["mats"]]
    src = model.head_part()
    src.data.vertices = [model.Vert(EYE[0])]
    # Same path as every head vertex: reshape, drop to the floor, scale.
    body = model.reshape(src, EYE.copy())[0]
    M["eye"] = model.to_gltf((body - [0, 0, M["floor"]]) * M["scale"])


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=Path(__file__).parents[2] / "game/assets/characters/seris/pixel/seris_small")
    out: Path = ap.parse_args().out
    for layer in ("body", "weapon"):
        (out / layer).mkdir(parents=True, exist_ok=True)
    load()
    jobs, facings = [], {}
    for f in FACINGS:
        facings[f] = {}
        for clip, count in (("idle", 8), ("run", 8)):
            facings[f][clip] = ["%s_%s_%d.png" % (f, clip, i) for i in range(count)]
            jobs += [(f, clip, n, i / count) for i, n in enumerate(facings[f][clip])]
        for clip, drawings in DRAWINGS.items():
            starts = [a for a, _ in drawings] + [round(model.CLIPS[clip] * 60)]
            names = ["%s_%s_%d.png" % (f, clip, i) for i in range(len(drawings))]
            jobs += [(f, clip, n, sec / model.CLIPS[clip]) for n, (_, sec) in zip(names, drawings)]
            facings[f][clip] = [n for n, a, b in zip(names, starts, starts[1:]) for _ in range(b - a)]
    with Pool() as pool:  # forked: workers share the loaded model
        for name, body, weapon in pool.imap_unordered(draw, jobs):
            Image.fromarray(body).save(out / "body" / name)
            Image.fromarray(weapon).save(out / "weapon" / name)
    for fixed in sorted(OVERRIDES.glob("*/*.png")):  # drawings retouched by hand replace the rendered ones
        shutil.copyfile(fixed, out / fixed.parent.name / fixed.name)
    (out / "sheet.json").write_text(json.dumps({
        "source": "rendered from the slim low-poly Seris by tools/art_pipeline/pixel_render.py", "fps": {**FPS, **{k: 60 for k in DRAWINGS}},
        "pixel_height": PIXEL_HEIGHT, "canvas": CANVAS, "layers": {"body": BODY_AT, "weapon": (0, 0)}, "facings": facings}, indent=1) + "\n", encoding="utf-8")
    print("%d frames, palette of %d colours" % (len(jobs), len(COLORS) + 1))


if __name__ == "__main__":
    main()
