"""Seris as a small 3D model: the source her pixel-art sprites are rendered from (see pixel_render.py, ADR 0012).

Reads the geometry of ChatGPT's Blender script (sources/seris_vaun_hero_chatgpt.py, the approved Seris design)
without Blender: the modelling part of the script only does vector maths, so a small stand-in for `mathutils` and
the script's own `mesh()` helper are enough to collect every part. Then it drops detail smaller than a pixel,
changes the proportions, adds the scythe, a skeleton and every clip.

Run directly it writes a skinned GLB with a pixel texture, to look at the model in Blender:
python tools/art_pipeline/lowpoly_model.py [--out build/seris_model]
"""
import argparse
import io
import json
import struct
from collections import defaultdict
from math import atan2, cos, pi, radians, sin, sqrt
from pathlib import Path
from unittest.mock import MagicMock

import numpy as np
from PIL import Image

SOURCE = Path(__file__).parent / "sources" / "seris_vaun_hero_chatgpt.py"
HEIGHT = 1.75          # final height in metres, same as the pixel sprite card
TEXELS_PER_M = 62.0    # the pixel sprite is 107 px for 1.75 m, so both styles share one pixel size
FACE_TEXELS = 2.0      # the face gets twice the density, or the eyes would be two pixels wide
FPS = 60


# --- stand-in for mathutils ----------------------------------------------------------------------------------

class Vec:
    def __init__(self, v):
        self.a = np.array([float(c) for c in v])

    def __iter__(self): return iter(self.a.tolist())
    def __len__(self): return len(self.a)
    def __getitem__(self, i): return float(self.a[i])
    def __add__(self, o): return Vec(self.a + np.array(list(o)))
    def __sub__(self, o): return Vec(self.a - np.array(list(o)))
    def __neg__(self): return Vec(-self.a)
    def __mul__(self, k): return Vec(self.a * k)
    __rmul__ = __mul__
    def __truediv__(self, k): return Vec(self.a / k)
    def dot(self, o): return float(self.a @ o.a)
    def cross(self, o): return Vec(np.cross(self.a, o.a))
    def lerp(self, o, t): return Vec(self.a + (o.a - self.a) * t)
    def copy(self): return Vec(self.a)
    length = property(lambda s: float(np.linalg.norm(s.a)))

    def normalized(self):
        n = np.linalg.norm(self.a)
        return Vec(self.a / n if n > 1e-12 else self.a)

    def orthogonal(self):
        axis = np.eye(3)[int(np.argmin(np.abs(self.a)))]
        return Vec(np.cross(self.a, axis))

    xyz = property(lambda s: Vec(s.a[:3]))


for _i, _k in enumerate("xyzw"):
    setattr(Vec, _k, property(lambda s, i=_i: float(s.a[i]), lambda s, v, i=_i: s.a.__setitem__(i, v)))


class Mat:
    def __init__(self, m): self.m = m
    def __matmul__(self, v): return Vec(self.m @ v.a)

    @staticmethod
    def Rotation(t, _size, _axis):
        return Mat(np.array([[cos(t), -sin(t), 0], [sin(t), cos(t), 0], [0, 0, 1]]))


class Vert:
    def __init__(self, co): self.co = Vec(co)


class Part(MagicMock):
    """What the script gets back from mesh(): vertices it may still move, plus our bookkeeping."""


def collect_parts() -> list:
    """Runs the modelling sections of the source script and returns its parts in rest pose."""
    src = SOURCE.read_text(encoding="utf-8")
    src = src[src.index("def bridge("):src.index("def origin(")]
    for old, new in [
        ("\npaint_face()\n", "\n"), ("paint_iris(s,suf),head", "'Amber',head"),
        ("k=min(1.,max(0.,(1.105-z)/.83))", "k=0"), ("t=max(0,(1.06-z)/.65)", "t=0"),  # no wind sweep in rest
        ("    next(n for n in M[k].node_tree.nodes if n.type=='EMISSION').inputs[1].default_value=power", "    pass"),
        ("strip('Torn ivory tabard',list(zip(*[mids(col) for col in zip(*rows)]))", "strip('Torn ivory tabard',[r[::2] for r in rows]"),
        ("steps=3 if name.startswith('Gathered') else (2 if", "steps=1 if name.startswith('Gathered') else (1 if"),
        ("max(p.w,.00014)", "1.3*max(p.w,.00014)"),  # fewer, thicker locks
        ("bone,axis=(0,0,1),n=7):", "bone,axis=(0,0,1),n=5):"),
        ("for i in range(36):\n        t=i*pi/18", "for i in range(12):\n        t=i*pi/6"),
        ("width=.021*", "width=.034*"),
    ]:
        assert src.count(old) == 1, old
        src = src.replace(old, new)
    parts: list = []

    def mesh(label, verts, faces, mat, bind, group=None, mirror=False, indices=None, **_kw):
        p = Part()
        p.label = label
        p.name = "%s | %s" % (group or ns["section"], label)
        p.group = group or ns["section"]
        p.data.vertices = [Vert(v) for v in verts]
        p.faces = [list(f) for f in faces]
        p.mats = [mat] if isinstance(mat, str) else list(mat)
        p.ids = list(indices) if indices is not None else [0] * len(faces)
        p.bind = "hand.R" if isinstance(bind, Part) else bind
        p.mirror = mirror
        parts.append(p)
        return p

    ns = dict(V=Vec, Matrix=Mat, sin=sin, cos=cos, pi=pi, radians=radians, np=np, GAME_LOD=True, parts=parts,
              mesh=mesh, section="Body", budget={}, groups=defaultdict(MagicMock), M=defaultdict(MagicMock))
    head, tail = src.split("sides=[(1,'.L'),(-1,'.R')]")
    exec(compile(head, str(SOURCE), "exec"), ns)
    ns["mesh"] = mesh
    lower_sides(ns)
    exec(compile("sides=[(1,'.L'),(-1,'.R')]" + tail, str(SOURCE), "exec"), ns)
    return parts


def lower_sides(ns: dict) -> None:
    """Fewer sides on every tube. lathe, tube and bell are defined later, so they are trimmed by dropping parts."""
    barrel = ns["barrel"]

    def chunky(label, profile, mat, bind, n=12, half=False, **kw):
        return barrel(label, profile, mat, bind, 8 if half else min(n, 7), half, **kw)
    ns["barrel"] = chunky


DROP = ("Filament", "Flyaway", "Wisp", "Loose spiral 1", "Loose spiral 2", "Loose spiral 3", "Crown sweep", "Cheek wisp",
        "Brow sweep", "Face", "Ear", "Finger", "Thumb", "Belt cord", "Tassel pleat", "Hem scroll", "Cuff scroll",
        "Back link", "Back chime", "Filigree", "Soul fire", "Ember", "Glow", "Telescopic", "Axle", "Guard axle",
        "Guard incision", "Hair pin", "Neck binding", "Blouse placket", "Tabard |", "Part.R", "Veil 2", "Gathered wave 01", "Gathered wave 04", "Gathered wave 07", "Veil 0", "Pauldron |", "Back |", "Button",
        "Ankle cross", "Thigh clasp", "Knot wrap", "Pouch flap", "Slash belt", "Waist tongue", "Boot clasp 1",
        "Rope winding 1", "Arm", "Stays band", "Chest clasp", "Vamp clasp", "Pouch buckle", "Toe welt")


# Detail that is smaller than a pixel in the small sprites, where it reads as noise, and the front locks that read
# as a beard once the face is five pixels wide.
SMALL_DROP = ("Cheek tendril", "Veil 3", "Swept section 3", "Tail chime", "Fold chime", "Lowest chime", "Shoulder chime",
              "Back ", "Boot clasp", "Calf strap", "Thigh strap", "Instep strap", "Ankle fold", "Cord drop", "Tassel",
              "Square knot", "Rope winding", "Diagonal belt", "Belt tongue", "Frame upright", "Pendant fold",
              "Turnback", "Cuff linen", "Hair bell")
SMALL_MATS = {"Blouse": "Hide", "Waist belt": "Brass"}


def keep(p) -> bool:
    if STYLE["small"] and p.label.startswith(SMALL_DROP):
        return False
    if p.group == "Portrait" or p.label.startswith(DROP):
        return False
    if p.label.startswith("Suspension"):
        return int(p.label.split()[1].split(".")[0]) % 3 == 0
    return True


# --- proportions ---------------------------------------------------------------------------------------------

NECK = np.array([0.0, 0.012, 1.44])
# "chunky" is the low-poly 3D model (about 4.5 heads). "slim" is what pixel_render.py turns into small sprites.
STYLES = {"chunky": dict(leg=.68, torso=.84, width=1.24, head=1.62, boots=.22, rigid=1.35, small=False),
          "slim": dict(leg=.90, torso=.92, width=1.0, head=1.80, boots=.20, rigid=1.2, small=True)}
STYLE = dict(STYLES["chunky"])
GRIP = np.array([-0.277, -0.108, 0.848])
LANTERN = np.array([0.218, -0.158, 0.851])


def squash(p: np.ndarray) -> np.ndarray:
    """Body: shorter and wider. Legs lose more height than the torso."""
    q = np.array(p, float)
    z = q[..., 2].copy()
    q[..., 0] *= STYLE["width"]
    q[..., 1] *= STYLE["width"]
    q[..., 2] = np.where(z < 0.9, z * STYLE["leg"], 0.9 * STYLE["leg"] + (z - 0.9) * STYLE["torso"])
    boots = np.clip((0.35 - z) / 0.25, 0, 1)  # big feet read well from an isometric camera
    sx = np.sign(q[..., 0]) * 0.104 * STYLE["width"]
    q[..., 0] = sx + (q[..., 0] - sx) * (1 + STYLE["boots"] * boots)
    q[..., 1] *= 1 + 0.15 * boots
    return q


def rigid(p: np.ndarray, pivot: np.ndarray, scale: float, rot: np.ndarray = np.eye(3)) -> np.ndarray:
    return squash(pivot) + scale * (p - pivot) @ rot.T


def rot_x(t: float) -> np.ndarray:
    return np.array([[1, 0, 0], [0, cos(t), -sin(t)], [0, sin(t), cos(t)]])


def reshape(p, v: np.ndarray) -> np.ndarray:
    if p.group == "Scythe":
        return rigid(v, GRIP, 1.0)
    if p.group == "Vigil" or p.label.startswith("Vigil"):
        return rigid(v, GRIP, 1.12, rot_x(radians(-38)))
    if p.group == "Lantern" and not p.label.startswith("Suspension"):
        return rigid(v, LANTERN + [0.03, 0, 0], 1.45)
    if p.group == "Bells" and p.bind != "spine.006" and "pauldron" not in p.label:
        top = v[np.argmax(v[:, 2])]
        return rigid(v, top, STYLE["rigid"])
    if p.bind == "spine.006":
        q = NECK + (v - NECK) * STYLE["head"]
        long_hair = v[:, 2] < NECK[2]
        q[long_hair, 2] = NECK[2] + (v[long_hair, 2] - NECK[2]) * 1.0
        q[:, 0] = np.where(v[:, 0] < -0.14, NECK[0] - 0.14 * STYLE["head"] + (v[:, 0] + 0.14) * 0.95, q[:, 0])
        return q - NECK + squash(NECK) - [0, 0, 0.012]
    if p.label.startswith("Hand"):
        c = v.mean(0)
        return squash(c) + (v - c) * 1.45
    return squash(v)


def head_part() -> Part:
    """A simple faceted head whose front is one flat-ish mask for the painted face."""
    rows = [(1.468, .030, .055, -.072), (1.492, .062, .070, -.090), (1.53, .083, .095, -.098),
            (1.60, .090, .115, -.096), (1.655, .078, .1, -.08), (1.69, .03, .04, -.03)]
    cols = [(-1, .1), (-.72, .85), (0, 1), (.72, .85), (1, .1), (.6, -.8), (-.6, -.8)]
    verts, faces = [], []
    for j, (z, w, back, front) in enumerate(rows):
        for x, d in cols:
            verts.append((x * w, front * d if d > 0 else -back * d, z))
        if j:
            n = len(cols)
            faces += [[(j - 1) * n + i, (j - 1) * n + (i + 1) % n, j * n + (i + 1) % n, j * n + i] for i in range(n)]
    faces += [list(range(7))[::-1], list(range(35, 42))]
    p = Part()
    p.label, p.group, p.bind, p.mirror = "Head", "Body", "spine.006", False
    p.data.vertices = [Vert(v) for v in verts]
    p.faces, p.mats, p.ids = faces, ["Face"], [0] * len(faces)
    return p


HAFT = rot_x(radians(-38)) @ np.array([0, 0, -1.0])  # the way the sword points at rest: forward and down
_DROOP = radians(38)  # the blade hangs below the sweep, or it would be edge-on to the camera in every swing
# The scythe blade leads a right-to-left sweep.
SWING = np.array([cos(_DROOP), 0, 0]) + sin(_DROOP) * np.cross([1.0, 0, 0], HAFT)


def scythe_parts() -> list:
    """Vigil's reaper form: long haft, bell collar and one big crescent blade."""
    up = np.cross(SWING, HAFT)
    out = []

    def part(label, verts, faces, mats, ids=None):
        p = Part()
        p.label, p.group, p.bind, p.mirror = label, "Scythe", "hand.R", False
        p.data.vertices = [Vert(v) for v in verts]
        p.faces, p.mats, p.ids = faces, mats, ids or [0] * len(faces)
        out.append(p)

    def ring(at, rad, n=5):
        return [GRIP + HAFT * at + rad * (SWING * cos(2 * pi * i / n) + up * sin(2 * pi * i / n)) for i in range(n)]

    def tube(label, rows, mats, ids):
        verts = [v for at, rad in rows for v in ring(at, rad)]
        faces = [[j * 5 + i, j * 5 + (i + 1) % 5, j * 5 + 5 + (i + 1) % 5, j * 5 + 5 + i] for j in range(len(rows) - 1) for i in range(5)]
        part(label, verts, faces, mats, [k for k in ids for _ in range(5)])
    tube("Haft", [(-.42, .020), (.92, .018)], ["Hide"], [0])
    tube("Collar", [(-.46, .012), (-.40, .034), (-.36, .02)], ["Brass"], [0, 0])
    tube("Bell collar", [(.70, .022), (.76, .036), (.86, .062), (.90, .070)], ["Brass"], [0, 0, 0])
    outer, inner = [], []
    for i in range(8):
        t = i / 7
        a = 1.95 * t
        outer.append(GRIP + HAFT * (.98 - .62 * (1 - cos(a)) + .10 * sin(a)) + SWING * (-.10 + .80 * sin(a) / sin(1.571)))
        inner.append(outer[-1] - (HAFT * cos(a * .8) + SWING * sin(a * .8) * .6) * .21 * (1 - t) ** .75)
    verts, faces, ids = [], [], []
    for o, n in zip(outer, inner):
        verts += [o, o * .55 + n * .45 + up * .016, n, o * .55 + n * .45 - up * .016]
    for j in range(7):
        for k in range(4):
            faces.append([j * 4 + k, j * 4 + (k + 1) % 4, j * 4 + 4 + (k + 1) % 4, j * 4 + 4 + k])
            ids.append(1 if k in (0, 3) else 0)
    part("Reaper blade", verts, faces, ["Iron", "Steel"], ids)
    return out


# --- skeleton ------------------------------------------------------------------------------------------------

BONES = {  # name: (parent, joint position in the source figure)
    "hips": (None, (0, .008, .90)), "spine": ("hips", (0, .008, 1.05)), "chest": ("spine", (0, .008, 1.22)),
    "head": ("chest", tuple(NECK)),
    "coat_l": ("hips", (.12, .03, 1.08)), "coat_r": ("hips", (-.12, .03, 1.08)), "coat_b": ("hips", (0, .09, 1.08)),
    "tabard": ("hips", (0, -.12, 1.08)), "lantern": ("hips", (.150, -.085, 1.10)),
    "hair_a": ("head", (-.12, .12, 1.52)), "hair_b": ("hair_a", (-.27, .20, 1.28)),
}
HIDDEN = .001  # scale of the weapon form that is not in use
for _s, _k in ((1, "_l"), (-1, "_r")):
    BONES.update({
        "arm" + _k: ("chest", (.150 * _s, 0, 1.372)), "fore" + _k: ("arm" + _k, (.206 * _s, 0, 1.122)),
        "hand" + _k: ("fore" + _k, (.269 * _s, -.066, .935)),
        "thigh" + _k: ("hips", (.082 * _s, .01, .90)), "shin" + _k: ("thigh" + _k, (.098 * _s, -.01, .494)),
        "foot" + _k: ("shin" + _k, (.104 * _s, 0, .1))})
BONES.update({"sword": ("hand_r", tuple(GRIP)), "scythe": ("hand_r", tuple(GRIP)),
              # Empty markers on the scythe blade: the slash smear is swept between them.
              "smear_in": ("scythe", tuple(GRIP + HAFT * .62)), "smear_out": ("scythe", tuple(GRIP + HAFT * 1.0 + SWING * .30)),
              "edge_in": ("sword", tuple(GRIP + HAFT * .30)), "edge_out": ("sword", tuple(GRIP + HAFT * .86))})
SOURCE_BONES = {"spine": "hips", "spine.001": "spine", "spine.002": "spine", "spine.003": "chest", "spine.004": "chest",
                "spine.005": "head", "spine.006": "head", "upper_arm": "arm", "forearm": "fore", "hand": "hand",
                "thigh": "thigh", "shin": "shin", "foot": "foot"}


def my_bone(name: str) -> str:
    if name in SOURCE_BONES:
        return SOURCE_BONES[name]
    base, side = name.rsplit(".", 1)
    return SOURCE_BONES[base] + "_" + side.lower()


def smooth(t: float) -> float:
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def weights(p, v: np.ndarray) -> dict:
    """Bone weights of one source vertex."""
    x, y, z = v
    if p.group == "Lantern":
        return {"lantern": 1.0}
    if p.group == "Scythe":
        return {"scythe": 1.0}
    if p.group == "Vigil" or p.label.startswith("Vigil"):
        return {"sword": 1.0}
    if p.group == "Hair" and p.label.startswith(("Gathered", "Loose")):
        a, b = smooth((1.56 - z) / .16), smooth((1.34 - z) / .22)
        return {"head": 1 - a, "hair_a": a * (1 - b), "hair_b": a * b}
    if p.label.startswith(("Torn ivory", "Cord drop", "Tassel")):
        f = smooth((1.10 - z) / .18)
        return {"hips": 1 - f, "tabard": f}
    if p.label.startswith(("Cape coat", "Turnback", "Pendant", "Worn rear", "Tail chime", "Fold chime", "Lowest chime")):
        f = smooth((1.14 - z) / .30)
        back = smooth((y - .02) / .12) * smooth(1.25 - abs(x) / .16)
        return {"hips": 1 - f, "coat_b": f * back, ("coat_l" if x > 0 else "coat_r"): f * (1 - back)}
    if isinstance(p.bind, str):
        return {my_bone(p.bind): 1.0}
    chain = list(dict.fromkeys(my_bone(b) for b in p.bind))
    up = BONES[chain[-1]][1][2] > BONES[chain[0]][1][2]
    out = {chain[0]: 1.0}
    for prev, nxt in zip(chain, chain[1:]):
        t = smooth(.5 + (z - BONES[nxt][1][2]) * (1 if up else -1) / .09)
        out = {k: w * (1 - t) for k, w in out.items()}
        out[nxt] = t
    return out


# --- pixel texture -------------------------------------------------------------------------------------------

def hexes(*names: str) -> np.ndarray:
    return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in names], float)


# dark, mid, light, highlight. Hues from the approved sheet, spread wider so four steps still read at this size.
PALETTE = {
    "Skin": hexes("B4695F", "DE9C86", "F7CDB4", "FFE2CC"), "Ash": hexes("6B5360", "957E88", "C3B0B5", "E6D9D8"),
    "Wine": hexes("3A101E", "611A2B", "8C2A3B", "AE3F49"), "Velvet": hexes("2C0D1A", "4A1422", "6B1F2F", "8C2A3B"),
    "Ivory": hexes("8F7470", "C2A898", "EBD6BF", "FFF1DC"), "Rope": hexes("7C5638", "B08A58", "DDBF87", "F6E2B0"),
    "Brass": hexes("6A3818", "A8682A", "DE9F45", "FFD983"), "Iron": hexes("1D171F", "322A35", "4C4250", "7A6E80"),
    "Pants": hexes("1E1319", "302027", "432E35", "574048"), "Hide": hexes("20130F", "3A241D", "58392B", "7A523A"),
    "Belt": hexes("2A1813", "4A2D22", "6C4631", "8F6242"), "Steel": hexes("565666", "8D8E9E", "C6C8D2", "F6F4F2"),
    "Enamel": hexes("0F5C5A", "1FA596", "4FE8D0", "D8FFF4"),
}
ALIAS = {"Curl": "Ash", "Silk": "Ash", "Lining": "Velvet", "Edge": "Wine", "Braid": "Brass", "EdgeLight": "Steel",
         "Amber": "Brass"}
SHADE = {"Curl": -.10, "Silk": .12, "Lining": -.2, "Edge": -.1, "EdgeLight": .35}
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 - .47

FACE_KEY = {"s": "F7CDB4", "S": "FFE2CC", "d": "DE9C86", "r": "E8A08C", "k": "2A1420", "w": "FFF6EA", "a": "E79A2E",
            "A": "FFD15C", "b": "7A3A1C", "h": "6B5360", "c": "A8433F", "m": "A4504C", "n": "D08A78"}
# Seen from the front: image left is her right side (-X), where the scar and the uncovered eye are.
FACE = """
ssssssssssssssssssssss
sshhhhhssssssshhhhhsss
shhhhhhhssssshhhhhhhss
ssssssssssssssssssssss
sskkkkkksssssskkkkkkss
skkkkkkkksssskkkkkkkks
skwbbbbkwsssswkbbbbwks
sswbkkAbwsssswbkkAbwss
sswbkkabwsssswbkkabwss
sswaaaabwsssswbaaaawss
ssswAAawsssssswaAAwsss
sssddddssssssssddddsss
crssccrsssssssssrrrsss
ssccrrssscsnnsssrrrsss
ssrccsssssssssssssssss
sccsscssssssssssssssss
csssssssssssssssssssss
sssssssssmmmmsssssssss
ssssssssssddssssssssss
ssssssssssssssssssssss
""".split()
FACE_BOX = (-.080, .080, 1.472, 1.625)  # x0, x1, z0, z1 in source coordinates

SIGIL = """
#.....#
##...##
.#####.
#..#..#
.......
...#...
..##...
..#..#.
.##.##.
..###..
""".split()


def in_sigil(u: float, v: float) -> bool:
    """u, v in 0..1 from the sigil's top left."""
    i, j = int(v * len(SIGIL)), int(u * len(SIGIL[0]))
    return 0 <= u < 1 and 0 <= v < 1 and SIGIL[i][j] == "#"


def texel(p, mat: str, src: np.ndarray, n: np.ndarray, ij: tuple) -> np.ndarray:
    """Colour of one texel. src: point in the source figure, n: face normal (Blender axes)."""
    x, y, z = src
    if mat == "Face":
        x0, x1, z0, z1 = FACE_BOX
        u, v = (x - x0) / (x1 - x0), (z1 - z) / (z1 - z0)
        if n[1] < -.35 and 0 <= u < 1 and 0 <= v < 1:
            return hexes(FACE_KEY[FACE[int(v * len(FACE))][int(u * len(FACE[0]))]])[0]
        mat = "Skin"
    if p.label.startswith("Bell pauldron") and n[1] < .2:
        a = atan2(-x - .165, -y)
        if in_sigil((a + .35) / 1.35, (1.352 - (z + .235 * (-x - .165))) / .112):
            return PALETTE["Brass"][3]
    if p.label.startswith("Torn ivory") and in_sigil((x + .02) / .125, (.88 - z) / .21):
        return PALETTE["Wine"][1]
    if p.label.startswith("Fitted jacket") and y > .03 and in_sigil((x + .085) / .17, (1.37 - z) / .21):
        return PALETTE["Brass"][2]
    ramp = PALETTE[ALIAS.get(mat, mat)]
    tone = .50 + .30 * n[2] - .10 * n[1] + SHADE.get(mat, 0)
    if p.label.startswith(("Cape coat", "Worn rear", "Turnback", "Pendant")):
        tone += .10 * sin(26 * atan2(x, -y)) - .28 * smooth((.85 - z) / .5)
    elif p.group == "Hair":
        tone += (.24 if 1.62 < z + .25 * abs(x) < 1.655 else 0) - .30 * smooth((1.50 - z) / .5) - .06
    elif p.label.startswith(("Trouser", "Boot", "Riding")):
        tone += .12 * sin(40 * z)
    elif mat == "Enamel":
        tone = .95 - 9 * abs(z - LANTERN[2]) + .2 * sin(60 * z + 40 * x)
    tone += BAYER[ij[0] % 4, ij[1] % 4] * .035
    return ramp[int(np.clip(tone * 4, 0, 3))]


class Atlas:
    """Shelf packer: every polygon gets its own small chart, painted texel by texel."""

    def __init__(self, size: int):
        self.size, self.x, self.y, self.h = size, 0, 0, 0
        self.rgb = np.zeros((size, size, 3), np.uint8)
        self.glow = np.zeros((size, size, 3), np.uint8)

    def place(self, w: int, h: int) -> tuple:
        if self.x + w > self.size:
            self.x, self.y, self.h = 0, self.y + self.h, 0
        assert self.y + h <= self.size, "atlas full"
        at = (self.x, self.y)
        self.x += w
        self.h = max(self.h, h)
        return at

    def paint(self, p, mat: str, src: np.ndarray, pos: np.ndarray) -> tuple:
        """Paints one polygon. Returns its UVs and flat normal."""
        n = np.zeros(3)
        for i in range(len(pos)):  # Newell: robust for bent quads
            n += np.cross(pos[i], pos[(i + 1) % len(pos)])
        n /= max(np.linalg.norm(n), 1e-9)
        u = np.array([-n[1], n[0], 0.0])
        u = u / np.linalg.norm(u) if np.linalg.norm(u) > .2 else np.array([1.0, 0, 0])
        v = np.cross(n, u)
        density = TEXELS_PER_M * (FACE_TEXELS if mat == "Face" else 1.0)
        st = np.stack([pos @ u, pos @ v], 1) * density
        lo = np.floor(st.min(0)) - 1
        w, h = (np.ceil(st.max(0)) - lo + 1).astype(int)
        x0, y0 = self.place(w, h)
        # Affine map from chart texels back to the source figure, where the painting rules are written.
        fit, *_ = np.linalg.lstsq(np.c_[st, np.ones(len(st))], src, rcond=None)
        outward = n if (pos.mean(0) - [0, 0.02, pos.mean(0)[2]]) @ n >= -1e-6 else -n
        for j in range(h):
            for i in range(w):
                s = np.clip(np.array([lo[0] + i + .5, lo[1] + j + .5]), st.min(0), st.max(0))
                c = texel(p, mat, np.r_[s, 1] @ fit, outward, (int(lo[0]) + i, int(lo[1]) + j))
                self.rgb[y0 + j, x0 + i] = c
                if mat == "Enamel":
                    self.glow[y0 + j, x0 + i] = c
        return (st - lo + [x0, y0]) / self.size, n


# --- animation -----------------------------------------------------------------------------------------------

def euler(x: float = 0, y: float = 0, z: float = 0) -> list:
    """Quaternion (x, y, z, w) for rotations about glTF axes, applied X then Z then Y."""
    def q(axis, a):
        return np.r_[np.eye(3)[axis] * sin(a / 2), cos(a / 2)]

    def mul(a, b):
        return np.r_[a[3] * b[:3] + b[3] * a[:3] + np.cross(a[:3], b[:3]), a[3] * b[3] - a[:3] @ b[:3]]
    return mul(q(1, y), mul(q(2, z), q(0, x))).tolist()


# Keyed clips, at the lengths the game already times hits with (game/data/characters/seris/anims.json).
# time (s): yaw of hips, spine, chest; lean; dip of the hips; arm_r x, z; fore_r x; hand_r x; arm_l x, z; fore_l x; stride
REST = (0, 0, -.10, .03, 0, -.10, -.20, -.30, .10, .05, .16, -.35, 0)
KEYS = {
    "heavy_attack": [  # reaper swing, hit at 0.42
        (.00, REST),
        (.16, (-.30, -.35, -.55, -.02, -.05, -.45, -.55, -.75, .15, -.55, .10, -.85, .2)),
        (.34, (-.45, -.55, -.85, -.08, -.09, -.60, -.75, -.80, .10, -.80, .05, -.95, .35)),
        (.365, (-.35, -.45, -.70, .02, -.09, -.55, -.60, -.70, .05, -.70, .08, -.85, .5)),
        (.44, (.35, .45, .75, .22, -.12, -.70, .15, -.35, 0, .20, .45, -.45, 1)),
        (.52, (.45, .55, .95, .20, -.12, -.72, .25, -.40, 0, .45, .55, -.40, 1)),
        (.64, (.38, .45, .80, .14, -.09, -.60, .15, -.45, 0, .40, .45, -.40, .8)),
        (.85, REST)],
    "attack": [  # rising sword cut, hit at 0.10
        (.00, (-.20, -.25, -.45, .06, -.05, .35, -.45, -.35, .10, -.35, .15, -.70, .3)),
        (.07, (-.25, -.30, -.55, .08, -.07, .45, -.55, -.30, .10, -.45, .15, -.80, .5)),
        (.135, (.25, .35, .60, .10, -.09, -1.55, .10, -.35, -.20, .35, .40, -.40, .9)),
        (.22, (.28, .40, .65, .06, -.08, -1.75, .15, -.40, -.25, .40, .45, -.35, .9)),
        (.367, REST)],
    "dodge": [  # low dash
        (.00, (.10, .10, .10, .30, -.16, .30, -.30, -.60, .30, .50, .30, -.70, .7)),
        (.05, (.20, .20, .25, .52, -.24, .85, -.35, -.40, .40, 1.00, .35, -.50, 1.2)),
        (.14, (.20, .20, .25, .46, -.22, .80, -.35, -.40, .40, .95, .35, -.50, 1.2)),
        (.20, (.05, .05, 0, .16, -.09, .20, -.25, -.40, .20, .30, .25, -.50, .5))],
    "hurt": [  # snapped back, then catches herself
        (.00, (-.10, -.10, -.20, -.30, -.03, -.70, -.80, -.50, .10, -.80, .80, -.60, -.3)),
        (.06, (-.15, -.20, -.30, -.46, -.05, -.95, -1.00, -.40, .10, -1.05, 1.00, -.40, -.5)),
        (.20, (-.05, -.10, -.20, -.16, -.10, -.40, -.50, -.60, .10, -.40, .45, -.80, -.2)),
        (.40, REST)],
    "special": [  # Last Rite: raises the scythe, sinks, then one full turn. Charge at 0.30, release at 0.70
        (.00, REST),
        (.22, (-.10, -.10, -.20, -.12, .03, -2.35, -.35, -.35, .10, -.60, .35, -1.10, .1)),
        (.42, (-.15, -.15, -.25, -.16, .04, -2.55, -.25, -.30, .10, -.80, .30, -1.30, .1)),
        (.60, (-.55, -.45, -.70, .04, -.17, -.75, -.70, -.70, .10, -.90, .10, -1.00, .8)),
        (.68, (-.60, -.50, -.80, .06, -.19, -.70, -.70, -.70, .10, -.90, .10, -1.00, .9)),
        (.82, (6.28, .35, .60, .16, -.16, -.72, .05, -.40, 0, .60, .70, -.40, 1)),
        (1.02, (6.40, .40, .70, .14, -.15, -.72, .15, -.42, 0, .60, .70, -.40, 1)),
        (1.22, (6.30, .10, .10, .05, -.05, -.30, -.10, -.40, .10, .20, .30, -.40, .3)),
        (1.50, (6.2832,) + REST[1:])],
    "form_shift": [  # shows the blade, it unfolds into the scythe and folds back
        (.00, REST),
        (.30, (-.10, -.15, -.25, -.06, 0, -1.05, -.35, -.70, .10, -.35, .25, -1.10, .1)),
        (.70, (-.10, -.15, -.30, -.08, .01, -1.15, -.35, -.65, .10, -.40, .25, -1.15, .1)),
        (1.00, REST)],
}
SMEARS = {  # clip: seconds drawn as a smear, and the two markers it is swept between
    "heavy_attack": (.36, .47, "smear_in", "smear_out"),
    "special": (.68, .82, "smear_in", "smear_out"),
    "attack": (.07, .135, "edge_in", "edge_out"),
}
SCYTHE = {"heavy_attack": (.06, .72), "special": (.05, 1.25), "form_shift": (.16, .72)}  # seconds: unfolds, folds back


def keyed_pose(clip: str, sec: float) -> tuple:
    keys = KEYS[clip]
    k = next((i for i in range(len(keys) - 1) if sec <= keys[i + 1][0] + 1e-6), len(keys) - 2)
    (t0, a), (t1, b) = keys[k], keys[k + 1]
    f = min((sec - t0) / (t1 - t0), 1.0)
    fast = SMEARS.get(clip, (1, 0))
    if not fast[0] < sec < fast[1]:
        f = smooth(f)
    hy, sy, cy, lean, dip, ax, az, fx, hx, lx, lz, lf, stride = (np.array(a) * (1 - f) + np.array(b) * f).tolist()
    yaw = (hy + sy + cy + pi) % (2 * pi) - pi
    drag = -yaw * .35  # hair and coat trail the turn
    return {
        "hips": euler(lean * .5, hy), "spine": euler(lean, sy), "chest": euler(lean, cy), "head": euler(-.26 - lean, -.75 * yaw),
        "arm_r": euler(ax, 0, az), "fore_r": euler(fx), "hand_r": euler(hx), "arm_l": euler(lx, 0, lz), "fore_l": euler(lf),
        "thigh_l": euler(-.06 - .75 * stride, -hy, .07), "shin_l": euler(.10 + .75 * stride), "foot_l": euler(-.04 - .02 * stride, .15),
        "thigh_r": euler(.05 + .42 * stride, -hy, -.07), "shin_r": euler(.06 + .25 * stride), "foot_r": euler(-.10 + .2 * stride, -.15),
        "coat_l": euler(.25 * stride, 0, .03 + .3 * drag), "coat_r": euler(.25 * stride, 0, -.03 + .3 * drag),
        "coat_b": euler(.04 + .35 * stride, 0, .5 * drag), "tabard": euler(-.2 * stride, 0, .3 * drag),
        "lantern": euler(.2 * stride, 0, .6 * drag), "hair_a": euler(.25 * stride, .6 * drag, .5 * drag),
        "hair_b": euler(.2 * stride, .5 * drag, .5 * drag),
    }, (0, dip, .10 * stride)


def weapon_scale(clip: str, t: float) -> dict:
    """The scythe unfolds during the windup and folds back at the end. Overshoot sells the snap."""
    sec = t * CLIPS[clip]
    out = 0.0
    if clip in SCYTHE:
        on, off = SCYTHE[clip]
        out = min(smooth((sec - on) / .10) * 1.12, 1.12 - smooth((sec - on - .10) / .08) * .12, 1 - smooth((sec - off) / .08))
    return {"scythe": max(out, HIDDEN), "sword": max(1 - smooth(out * 2), HIDDEN)}


def pose(clip: str, t: float) -> tuple:
    """Rotations per bone and hip offset at phase t (0..1). Limbs hang along -Y: negative X swings them forward."""
    if clip in KEYS:
        return keyed_pose(clip, t * CLIPS[clip])
    a = 2 * pi * t
    if clip == "idle":
        b = sin(a)
        return {
            "spine": euler(.03 + .015 * b), "chest": euler(.02 + .02 * b, -.10), "head": euler(-.26 - .02 * b, .12),
            "arm_l": euler(.05, 0, .16 + .02 * b), "fore_l": euler(-.35 - .03 * b), "arm_r": euler(-.10, 0, -.20 - .02 * b),
            "fore_r": euler(-.30), "hand_r": euler(.10 + .02 * b),
            "thigh_l": euler(-.06, 0, .07), "shin_l": euler(.10), "foot_l": euler(-.04, .15),
            "thigh_r": euler(.05, 0, -.07), "shin_r": euler(.06), "foot_r": euler(-.10, -.15),
            "coat_l": euler(0, 0, .03 + .025 * sin(a + 1)), "coat_r": euler(0, 0, -.03 + .025 * sin(a + 1)),
            "coat_b": euler(.04 + .03 * sin(a + .8)), "tabard": euler(.03 * sin(a + .5)),
            "lantern": euler(.04 * sin(a + 1.4), 0, .07 * sin(a + .4)),
            "hair_a": euler(.03 * sin(a + .9), 0, .04 * sin(a + .6)), "hair_b": euler(.04 * sin(a + 1.6), 0, .07 * sin(a + 1.4)),
        }, (0, -.006 + .006 * b, 0)
    s, c = sin(a), cos(a)
    out = {
        "hips": euler(.10, .16 * s, .03 * c), "spine": euler(.06, -.12 * s), "chest": euler(.04, -.22 * s),
        "head": euler(-.42, .18 * s),
        "arm_l": euler(.10 + .75 * s, 0, .22), "fore_l": euler(-.95 + .25 * s),
        "arm_r": euler(.35 - .45 * s, 0, -.32), "fore_r": euler(-.65 - .2 * s), "hand_r": euler(.55),
        "coat_l": euler(.42 + .12 * sin(2 * a + .6), 0, .10 + .07 * c), "coat_r": euler(.42 + .12 * sin(2 * a + .6), 0, -.10 + .07 * c),
        "coat_b": euler(.55 + .14 * sin(2 * a)), "tabard": euler(-.12 + .30 * abs(s), 0, .06 * c),
        "lantern": euler(.45 + .28 * sin(2 * a + .4), 0, .16 * s),
        "hair_a": euler(.40 + .09 * sin(2 * a + .8), 0, .10 * s), "hair_b": euler(.25 + .16 * sin(2 * a - .4), 0, .12 * sin(a - .8)),
    }
    for side, ph in (("_l", 0.0), ("_r", pi)):
        swing = sin(a + ph)
        lift = max(0.0, cos(a + ph))
        out["thigh" + side] = euler(-.22 - .72 * swing, 0, .03 if side == "_l" else -.03)
        out["shin" + side] = euler(.30 + 1.05 * lift - .15 * swing)
        out["foot" + side] = euler(.10 - .30 * swing + .25 * lift)
    return out, (0, .035 * abs(c) - .045, 0)


CLIPS = {"idle": 2.0, "run": 0.6, **{k: v[-1][0] for k, v in KEYS.items()}}


# --- GLB -----------------------------------------------------------------------------------------------------

def to_gltf(v: np.ndarray) -> np.ndarray:
    return np.stack([v[..., 0], v[..., 2], -v[..., 1]], -1)


class Glb:
    def __init__(self):
        self.bin = bytearray()
        self.views: list = []
        self.acc: list = []

    def view(self, raw: bytes) -> int:
        while len(self.bin) % 4:
            self.bin.append(0)
        self.views.append({"buffer": 0, "byteOffset": len(self.bin), "byteLength": len(raw)})
        self.bin += raw
        return len(self.views) - 1

    def add(self, arr, dtype, kind: str) -> int:
        a = np.asarray(arr, dtype)
        self.acc.append({"bufferView": self.view(a.tobytes()), "componentType": {"f4": 5126, "u1": 5121, "u4": 5125}[dtype],
                         "count": len(a), "type": kind, "min": np.atleast_1d(a.min(0)).tolist(), "max": np.atleast_1d(a.max(0)).tolist()})
        return len(self.acc) - 1

    def save(self, doc: dict, path: Path) -> None:
        while len(self.bin) % 4:
            self.bin.append(0)
        doc.update(accessors=self.acc, bufferViews=self.views, buffers=[{"byteLength": len(self.bin)}])
        js = json.dumps(doc, separators=(",", ":")).encode()
        js += b" " * (-len(js) % 4)
        path.write_bytes(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(self.bin)) + struct.pack("<II", len(js), 0x4E4F534A)
                         + js + struct.pack("<II", len(self.bin), 0x004E4942) + self.bin)


def png(arr: np.ndarray) -> bytes:
    buf = io.BytesIO()
    Image.fromarray(arr).save(buf, "PNG")
    return buf.getvalue()


def build(style: str) -> dict:
    """Triangles, skin weights and joints of one style, at final scale in Blender axes."""
    STYLE.update(STYLES[style])
    parts = [p for p in collect_parts() if keep(p)] + [head_part()] + scythe_parts()
    for p in parts if STYLE["small"] else []:
        p.mats = [next((m for k, m in SMALL_MATS.items() if p.label.startswith(k)), mat) for mat in p.mats]
    shaped = [(p, np.array([v.co.a for v in p.data.vertices])) for p in parts]
    posed = [reshape(p, v) for p, v in shaped]
    floor = min(v[:, 2].min() for p, v in zip(parts, posed) if p.group == "Leather")
    top = max(v[:, 2].max() for p, v in zip(parts, posed) if p.group == "Hair")
    scale = HEIGHT / (top - floor)
    names = list(BONES)
    joint = {k: (squash(np.array(at, float)) - [0, 0, floor]) * scale for k, (_, at) in BONES.items()}
    for k in ("hair_a", "hair_b"):
        joint[k] = (reshape(MagicMock(bind="spine.006", group="Hair", label="x"), np.array([BONES[k][1]], float))[0]
                    - [0, 0, floor]) * scale
    grip = (squash(GRIP) - [0, 0, floor]) * scale
    joint["hand_r"] = joint["hand_r"] * .4 + grip * .6
    for k in ("sword", "scythe", "smear_in", "smear_out", "edge_in", "edge_out"):
        joint[k] = grip + (np.array(BONES[k][1]) - GRIP) * scale

    atlas = Atlas(1024)
    pos, nor, uv, jnt, wgt, mats = [], [], [], [], [], []
    for (p, src), body in zip(shaped, posed):
        body = (body - [0, 0, floor]) * scale
        w = [sorted(((names.index(k), x) for k, x in weights(p, v).items() if x > .001), key=lambda t: -t[1])[:4] for v in src]
        copies = [(1, src, body)] + ([(-1, src * [-1, 1, 1], body * [-1, 1, 1])] if p.mirror else [])
        for sign, s, b in copies:
            for f, mid in zip(p.faces, p.ids):
                f = f if sign > 0 else f[::-1]
                if np.ptp(b[f], 0).max() < .004:
                    continue
                st, n = atlas.paint(p, p.mats[mid], s[f], b[f])
                for k in range(1, len(f) - 1):
                    mats.append(p.mats[mid])
                    for i in (0, k, k + 1):
                        pos.append(b[f[i]])
                        nor.append(n)
                        uv.append(st[i])
                        ws = w[f[i]] + [(0, 0.0)] * (4 - len(w[f[i]]))
                        tot = sum(x for _, x in ws)
                        jnt.append([j for j, _ in ws])
                        wgt.append([x / tot for _, x in ws])
    print("%s: %d triangles, %d parts, atlas filled to row %d of %d" % (style, len(pos) // 3, len(parts), atlas.y + atlas.h, atlas.size))
    return dict(pos=np.array(pos), nor=np.array(nor), uv=uv, jnt=np.array(jnt), wgt=np.array(wgt), mats=mats, names=names,
                joint=joint, atlas=atlas, floor=floor, scale=scale)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=Path(__file__).parents[2] / "build/seris_model")
    out: Path = ap.parse_args().out
    out.mkdir(parents=True, exist_ok=True)
    m = build("chunky")
    names, joint, atlas = m["names"], m["joint"], m["atlas"]
    g = Glb()
    attrs = {"POSITION": g.add(to_gltf(m["pos"]), "f4", "VEC3"), "NORMAL": g.add(to_gltf(m["nor"]), "f4", "VEC3"),
             "TEXCOORD_0": g.add(m["uv"], "f4", "VEC2"), "JOINTS_0": g.add(m["jnt"], "u1", "VEC4"), "WEIGHTS_0": g.add(m["wgt"], "f4", "VEC4")}
    nodes = []
    for k in names:
        parent = BONES[k][0]
        local = joint[k] - (joint[parent] if parent else 0)
        nodes.append({"name": k, "translation": to_gltf(local).tolist(), "children": [i for i, c in enumerate(names) if BONES[c][0] == k]})
        if not nodes[-1]["children"]:
            del nodes[-1]["children"]
    inv = np.tile(np.eye(4), (len(names), 1, 1))
    for i, k in enumerate(names):
        inv[i, 3, :3] = -to_gltf(joint[k])  # column-major: translation in the last row
    ibm = g.add(inv.reshape(-1, 16), "f4", "MAT4")
    nodes += [{"name": "Mesh", "mesh": 0, "skin": 0}, {"name": "Seris", "children": [0, len(names)]}]
    anims = []
    for clip, length in CLIPS.items():
        count = int(length * FPS) + 1
        frames = [pose(clip, i / (count - 1)) for i in range(count)]
        times = g.add([[i / FPS] for i in range(count)], "f4", "SCALAR")
        samplers, channels = [], []
        for k in frames[0][0]:
            samplers.append({"input": times, "output": g.add([f[0][k] for f in frames], "f4", "VEC4")})
            channels.append({"sampler": len(samplers) - 1, "target": {"node": names.index(k), "path": "rotation"}})
        scales = [weapon_scale(clip, i / (count - 1)) for i in range(count)]
        for k in scales[0]:
            samplers.append({"input": times, "output": g.add([[x[k]] * 3 for x in scales], "f4", "VEC3")})
            channels.append({"sampler": len(samplers) - 1, "target": {"node": names.index(k), "path": "scale"}})
        base = np.array(nodes[0]["translation"])
        samplers.append({"input": times, "output": g.add([base + f[1] for f in frames], "f4", "VEC3")})
        channels.append({"sampler": len(samplers) - 1, "target": {"node": 0, "path": "translation"}})
        anims.append({"name": clip, "samplers": samplers, "channels": channels})
    images = [{"mimeType": "image/png", "bufferView": g.view(png(a)), "name": n} for a, n in ((atlas.rgb, "albedo"), (atlas.glow, "glow"))]
    g.save({
        "asset": {"version": "2.0", "generator": "lowpoly_model.py"}, "scene": 0, "scenes": [{"nodes": [len(nodes) - 1]}],
        "nodes": nodes, "skins": [{"joints": list(range(len(names))), "inverseBindMatrices": ibm, "skeleton": 0}],
        "meshes": [{"name": "Seris", "primitives": [{"attributes": attrs, "material": 0}]}],
        "samplers": [{"magFilter": 9728, "minFilter": 9728, "wrapS": 33071, "wrapT": 33071}],
        "images": images, "textures": [{"source": 0, "sampler": 0}, {"source": 1, "sampler": 0}],
        "materials": [{"name": "Seris", "doubleSided": True, "emissiveTexture": {"index": 1}, "emissiveFactor": [1, 1, 1],
                       "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": 1}}],
        "animations": anims}, out / "seris_lowpoly.glb")


if __name__ == "__main__":
    main()
