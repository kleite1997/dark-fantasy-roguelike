"""Small pixel-art sprites of Seris, rendered from the slim version of the low-poly model.

Target look (Keanu's reference, 2026-12-25): a sprite about 54 px tall, few flat colours, dark body with a strong
silhouette, small bright accents, and swings drawn as one solid smear in two or three tones.
Each frame is rasterised at 5x, then every pixel takes the colour that covers most of it (accents count extra),
so there is no anti-aliasing and no colour outside the palette. Attack smears are swept from the scythe blade.

Usage: python tools/art_pipeline/pixel_render.py [--out game/assets/characters/seris/pixel/seris_small]
"""
import argparse
import json
from math import cos, pi, radians, sin
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from PIL import Image

import lowpoly_model as model

PIXEL_HEIGHT = 54
SS = 5                      # samples per pixel side
CANVAS = (144, 84)
PITCH = radians(14)         # low camera, like the approved sprites; the card in game undoes the real tilt
FACINGS = {"front_right": 48, "front_left": -48, "back_right": 132, "back_left": -132}
FPS = {"idle": 4, "run": 40 / 3, "heavy_attack": 60}
# Attack drawings: game tick each one starts on. Two smear drawings last 3 ticks each, the rest are held poses.
ATTACK = [(0, .05), (6, .13), (11, .22), (15, .33), (22, .405), (25, .455), (28, .49), (32, .535), (41, .66), (46, .76)]
ATTACK_TICKS = 51

RAMPS = {  # dark, base, light
    "hair": ("5C4A60", "A893A3", "E9DEDD"), "coat": ("26101F", "5A1930", "9C2C42"), "ivory": ("8C7168", "D3BBA2", "F0E2CA"),
    "skin": ("B4695F", "EDB795", "FAD7B8"), "gold": ("7A431E", "D08A32", "FFD36B"), "dark": ("1A1320", "35293D", "57475F"),
    "steel": ("565A6E", "A3A9BA", "F2F1EC"), "soul": ("17706F", "45DCC6", "DDFFF5"),
}
MATERIAL = {"Ash": "hair", "Curl": "hair", "Silk": "hair", "Wine": "coat", "Velvet": "coat", "Lining": "coat", "Edge": "coat",
            "Ivory": "ivory", "Rope": "ivory", "Skin": "skin", "Face": "skin", "Brass": "gold", "Braid": "gold", "Amber": "gold",
            "Iron": "dark", "Pants": "dark", "Hide": "dark", "Belt": "dark", "Steel": "steel", "EdgeLight": "steel", "Enamel": "soul"}
WEIGHT = {"gold": 1.5, "soul": 2.2, "steel": 1.5, "skin": 1.25}
GROUPS = list(RAMPS)
COLORS = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for g in GROUPS for h in RAMPS[g]], np.uint8)
COLOR_W = np.array([WEIGHT.get(g, 1.0) for g in GROUPS for _ in range(3)])
EYE = np.array([[-.036, -.094, 1.552]])  # her right eye; the fringe hides the other one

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


def smear(sec: float, yaw: float) -> list:
    """Crescent between the inner and outer blade markers, from where the swing started up to now."""
    start = model.SMEAR[0] + .012
    end = min(sec, model.SMEAR[1] + .01)
    tail = max(0.0, (sec - .465) / .085)           # after the swing the tail catches up with the blade
    start += (end - start) * min(tail, .97)
    if sec < start + .01 or tail >= 1:
        return []
    steps, tris = 26, []
    edge = []
    for i in range(steps + 1):
        f = i / steps
        b = bones("heavy_attack", (start + (end - start) * f) / model.CLIPS["heavy_attack"])
        a, o = b["smear_in"][1], b["smear_out"][1]
        o = o + (o - a) * .22
        width = f ** .6 * (1 - .9 * tail)
        inner = (a - o) * .55 + np.array([0, .40, 0])  # a curtain, not a flat ring: it must read from a low camera
        edge.append((o + inner * width, o))
    soul, rng = GROUPS.index("soul") * 3, np.random.default_rng(3)
    for i, ((a0, o0), (a1, o1)) in enumerate(zip(edge, edge[1:])):
        f = i / steps
        for lo, hi in ((0, .34), (.34, .72), (.72, 1)):  # inner, middle and outer band
            color = soul + (0 if hi < .5 and f > .3 else 1 if hi < 1 else 2)
            if f < .28 + rng.uniform(-.1, .1):
                color = soul + (2 if hi < 1 else 1)  # pale, ragged tail
            q = view(np.array([a0 + (o0 - a0) * lo, a0 + (o0 - a0) * hi, a1 + (o1 - a1) * hi, a1 + (o1 - a1) * lo]), yaw)
            tris += [(q[[0, 1, 2]], color), (q[[0, 2, 3]], color)]
    return tris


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
    pts = view(skinned, yaw).reshape(-1, 3, 3)
    c, s, cp, sp = cos(yaw), sin(yaw), cos(PITCH), sin(PITCH)
    vn = normal[::3] @ np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]).T
    vn = vn @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]]).T
    vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)
    vn *= np.where(vn[:, 2:] < 0, -1, 1)  # cloth is two-sided: light the side we see
    zbuf = np.full((CANVAS[1] * SS, CANVAS[0] * SS), -1e9)
    ids = np.full(zbuf.shape, -1)
    groups = M["groups"]
    for tri, n, g in zip(pts, vn, groups):
        raster(zbuf, ids, tri, GROUPS.index(g) * 3 + tone(g, n))
    if clip == "heavy_attack":
        for tri, color in smear(t * model.CLIPS[clip], yaw):
            raster(zbuf, ids, tri, color)

    h, w = CANVAS[1], CANVAS[0]
    cells = ids.reshape(h, SS, w, SS).transpose(0, 2, 1, 3).reshape(h, w, SS * SS)
    depth = zbuf.reshape(h, SS, w, SS).transpose(0, 2, 1, 3).reshape(h, w, SS * SS)
    votes = np.stack([(cells == k).sum(-1) * COLOR_W[k] for k in range(len(COLORS))], -1)
    pick = votes.argmax(-1)
    solid = (cells >= 0).sum(-1) >= SS * SS * .42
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
    img = np.zeros((h, w, 4), np.uint8)
    img[solid, :3] = COLORS[pick[solid]]
    img[solid, 3] = 255
    # The eye is one dark pixel over one amber pixel, placed where the head really is.
    r, o = world["head"]
    look = r @ np.array([0, 0, 1.0])
    if -sin(yaw) * look[0] + cos(yaw) * look[2] > .15:
        ex, ey, ed = view(r @ (M["eye"] - model.to_gltf(M["joint"]["head"])) + o, yaw) / [SS, SS, 1]
        x, y = int(ex), int(ey)
        if near[y, x] - ed < .10:
            img[y - 1, x] = (*COLORS[GROUPS.index("dark") * 3], 255)
            img[y, x] = (0xF0, 0x9A, 0x2A, 255)
    return name, img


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
    out.mkdir(parents=True, exist_ok=True)
    load()
    jobs, facings = [], {}
    for f in FACINGS:
        facings[f] = {}
        for clip, count in (("idle", 8), ("run", 8)):
            facings[f][clip] = ["%s_%s_%d.png" % (f, clip, i) for i in range(count)]
            jobs += [(f, clip, n, i / count) for i, n in enumerate(facings[f][clip])]
        starts = [a for a, _ in ATTACK] + [ATTACK_TICKS]
        names = ["%s_heavy_attack_%d.png" % (f, i) for i in range(len(ATTACK))]
        jobs += [(f, "heavy_attack", n, sec / model.CLIPS["heavy_attack"]) for n, (_, sec) in zip(names, ATTACK)]
        facings[f]["heavy_attack"] = [n for n, a, b in zip(names, starts, starts[1:]) for _ in range(b - a)]
    with Pool() as pool:  # forked: workers share the loaded model
        for name, img in pool.imap_unordered(draw, jobs):
            Image.fromarray(img).save(out / name)
    (out / "sheet.json").write_text(json.dumps({
        "source": "rendered from the slim low-poly Seris by tools/art_pipeline/pixel_render.py", "fps": FPS,
        "pixel_height": PIXEL_HEIGHT, "facings": facings}, indent=1) + "\n", encoding="utf-8")
    print("%d frames, palette of %d colours" % (len(jobs), len(COLORS) + 1))


if __name__ == "__main__":
    main()
