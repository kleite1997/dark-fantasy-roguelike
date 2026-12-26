"""Three takes on Seris, drawn from scratch: body on a 64x64 grid, weapon and smear on a larger layer."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

W, H, OX, OY = 144, 112, 40, 36          # weapon layer, and where the 64x64 body sits in it
K = 8                                    # shapes are cut at 8x and kept where they cover half a pixel
C = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) + (255,) for k, v in {
    "h0": "6A5670", "h1": "A493A8", "h2": "D9CCD6", "h3": "FBF4F4",
    "c0": "1C0D1B", "c1": "431329", "c2": "7E1F3A", "c3": "BC3A4C",
    "d0": "17121F", "d1": "2C2438", "d2": "4C4260", "g1": "D8942F", "g2": "FFDF75",
    "i1": "CDB8A8", "i2": "F6ECDC", "s0": "B8705F", "s1": "EDB696", "s2": "FFE0C6",
    "t0": "136068", "t1": "2FC4B4", "t2": "8FF2DC", "t3": "F0FFFA", "w0": "4B4F68", "w1": "9CA4BA", "w2": "F2F4F4"}.items()}
RIM = {"h": "h0", "c": "c0", "d": "d0", "g": "c0", "i": "c0", "s": "s0", "w": "d0"}
NAME = {v: k for k, v in C.items()}


def curve(pts, closed=True, n=8):
    m, out = len(pts), []
    for i in range(m if closed else m - 1):
        p = [pts[(i + k) % m] if closed else pts[min(max(i + k, 0), m - 1)] for k in (-1, 0, 1, 2)]
        for j in range(n):
            t = j / n
            out.append(tuple(.5 * (2 * p[1][a] + (p[2][a] - p[0][a]) * t + (2 * p[0][a] - 5 * p[1][a] + 4 * p[2][a] - p[3][a]) * t * t
                                   + (3 * p[1][a] - p[0][a] - 3 * p[2][a] + p[3][a]) * t ** 3) for a in (0, 1)))
    return out if closed else out + [pts[-1]]


class Layer:
    def __init__(self): self.im = Image.new("RGBA", (W, H))

    def fill(self, c, pts, only=None):
        m = Image.new("L", (W * K, H * K))
        ImageDraw.Draw(m).polygon([((x + OX) * K, (y + OY) * K) for x, y in pts], fill=255)
        m = m.resize((W, H), Image.BOX).point(lambda v: 255 if v >= 120 else 0)
        if only:                         # shade: only on top of pixels of these materials
            px, q = self.im.load(), m.load()
            for y in range(H):
                for x in range(W):
                    if q[x, y] and NAME.get(px[x, y], "-")[0] not in only: q[x, y] = 0
        self.im.paste(C[c], (0, 0), m)

    def poly(self, c, *p, only=None): self.fill(c, p, only)
    def blob(self, c, *p, only=None): self.fill(c, curve(p), only)

    def limb(self, c, *p, only=None):    # points are (x, y, width)
        q = curve(p2 := [(a, b) for a, b, _ in p], False) if len(p) > 2 else [(a, b) for a, b, _ in p]
        n, left, right = len(q) - 1, [], []
        for i, (x, y) in enumerate(q):
            f = i / n * (len(p) - 1); k = min(int(f), len(p) - 2)
            w = (p[k][2] + (p[k + 1][2] - p[k][2]) * (f - k)) / 2
            a, b = q[max(i - 1, 0)], q[min(i + 1, n)]
            dx, dy = b[0] - a[0], b[1] - a[1]; s = (dx * dx + dy * dy) ** .5 or 1
            left.append((x - dy / s * w, y + dx / s * w)); right.append((x + dy / s * w, y - dx / s * w))
        self.fill(c, left + right[::-1], only)

    def px(self, c, *p):
        for x, y in p: self.im.putpixel((x + OX, y + OY), C[c])

    def stamp(self, x, y, rows, ink, flip=False):
        for j, r in enumerate(rows):
            for i, k in enumerate(r):
                if k != ".": self.px(ink[k], (x + (len(r) - 1 - i if flip else i), y + j))

    def rim(self, skip=""):              # one pixel around the shape, in the dark tone of what it borders
        a, out = self.im.load(), self.im.copy()
        for y in range(1, H - 1):
            for x in range(1, W - 1):
                if a[x, y][3]: continue
                near = [NAME[a[x + i, y + j]][0] for i, j in ((0, -1), (-1, 0), (1, 0), (0, 1)) if a[x + i, y + j][3]]
                near = [n for n in near if n not in skip and n in RIM]
                if near: out.putpixel((x, y), C[RIM[near[0]]])
        self.im = out


HEAD = ["....2333322..",
        "..2233333322.",
        ".122333332222",
        ".122333222122",
        "1122332211122",
        "11223211sS122",
        "1122ssSSSS12.",
        "1122skkSSS12.",
        ".122sSaSSS12.",
        ".112sSSSS12..",
        "..12.SSSs12..",
        "..1...Ss.1..."]
INK = {"0": "h0", "1": "h1", "2": "h2", "3": "h3", "s": "s1", "S": "s2", "k": "d0", "a": "g1", "x": "s0"}


def head(b, x, y):
    b.blob("s1", (x + 4, y + 4), (x + 10, y + 4), (x + 10, y + 8), (x + 7, y + 12), (x + 4, y + 9))
    b.stamp(x, y, HEAD, INK)
    b.px("s0", (x + 8, y + 10))


def bow(b, x, y):
    b.blob("c2", (x, y), (x - 4, y - 5), (x - 8, y - 4), (x - 6, y)); b.blob("c1", (x, y), (x - 5, y + 1), (x - 9, y + 6), (x - 4, y + 5))
    b.px("c3", (x - 5, y - 4), (x - 4, y - 3), (x - 3, y - 2)); b.px("g2", (x, y), (x, y + 1)); b.px("g1", (x + 1, y + 1), (x + 1, y))


def lantern(b, x, y):
    b.poly("g1", (x, y), (x + 4, y), (x + 4, y + 1), (x, y + 1)); b.poly("t1", (x, y + 1), (x + 4, y + 1), (x + 4, y + 5), (x, y + 5))
    b.px("t3", (x + 1, y + 2), (x + 1, y + 3)); b.px("t2", (x + 2, y + 1), (x + 2, y + 2), (x + 1, y + 4)); b.px("g1", (x + 1, y + 5), (x + 2, y + 5), (x + 1, y - 1))


def advance():
    """A: stalking forward, scythe trailing behind."""
    b, w = Layer(), Layer()
    b.blob("h1", (40, 10), (31, 8), (24, 12), (17, 11), (9, 16), (2, 15), (8, 21), (15, 20), (20, 24), (28, 22), (36, 22))
    b.blob("h2", (38, 10), (31, 9), (24, 13), (17, 12), (10, 16), (17, 16), (23, 19), (30, 17), (37, 17))
    b.limb("h3", (33, 11, 1.4), (25, 14, 1.6), (17, 14, .8)); b.limb("h0", (34, 19, 1.2), (26, 20, 1.2), (18, 18, .7))
    b.blob("c0", (30, 34), (20, 40), (12, 50), (22, 48), (26, 54), (32, 46), (36, 40))                 # inside of the coat
    b.limb("d1", (31, 38, 6), (24, 47, 4), (15, 56, 3)); b.poly("d0", (16, 54), (18, 57), (13, 61), (9, 60), (12, 57))
    b.limb("d1", (34, 38, 7), (42, 45, 5), (41, 52, 3.6), (40, 58, 3.4)); b.poly("d1", (38, 57), (42, 57), (47, 60), (47, 62), (38, 62))
    b.limb("d2", (37, 39, 1.4), (42, 44, 1.6), (42, 51, 1)); b.px("g1", (39, 51), (40, 51), (41, 51), (42, 51))
    b.poly("c1", (33, 30), (24, 33), (15, 41), (3, 45), (11, 47), (7, 53), (17, 49), (18, 55), (26, 46), (33, 40), (38, 37))
    b.poly("c2", (33, 30), (24, 34), (16, 41), (8, 45), (17, 44), (26, 38), (36, 35)); b.limb("c3", (32, 32, 1), (25, 35, 1.4), (18, 41, .7))
    b.poly("i2", (35, 36), (39, 35), (38, 42), (34, 48), (35, 42)); b.px("i1", (37, 41), (36, 43), (35, 45), (38, 38))
    b.poly("c1", (34, 22), (42, 21), (43, 26), (40, 31), (40, 37), (32, 37), (33, 31)); b.poly("i2", (40, 23), (43, 23), (41, 29), (39, 29)); b.poly("d1", (35, 31), (40, 30), (40, 34), (34, 34)); b.px("g2", (38, 32), (39, 32))
    b.limb("c1", (42, 24, 4), (47, 29, 3.6), (50, 33, 3.4)); b.px("g1", (49, 34), (50, 33), (51, 32)); b.blob("s2", (50, 33), (53, 34), (52, 37), (49, 36))
    lantern(b, 40, 38)
    b.poly("c2", (36, 19), (34, 14), (33, 21), (38, 24), (42, 22)); b.px("g1", (34, 15), (34, 16), (33, 18), (33, 20), (35, 22), (37, 24))
    head(b, 36, 7); bow(b, 36, 11)
    b.limb("c2", (35, 25, 5), (29, 31, 4), (28, 37, 3.6)); b.blob("d1", (31, 22), (37, 21), (39, 25), (36, 29), (30, 28)); b.limb("g1", (30, 28.5, 1), (37, 28.5, 1)); b.px("d2", (33, 23), (34, 23), (35, 23), (33, 24)); b.px("g2", (34, 25))
    b.blob("s2", (27, 37), (31, 36), (32, 39), (28, 40))
    b.rim()
    w.limb("d2", (53, 34, 2), (-15, 45, 2)); w.px("g1", (45, 35), (45, 36), (10, 41), (10, 42))
    w.poly("g1", (-13, 42), (-9, 42), (-9, 47), (-14, 47)); w.px("g2", (-12, 43), (-12, 44))
    w.blob("w1", (-11, 43), (-21, 38), (-26, 27), (-23, 13), (-13, 3), (-18, 14), (-19, 25), (-16, 34), (-10, 40))
    w.blob("w2", (-12, 40), (-18, 33), (-21, 25), (-19, 14), (-13, 3), (-17, 15), (-18, 25), (-15, 33)); w.poly("w0", (-13, 47), (-10, 47), (-15, 54))
    w.rim(); return b, w, [(27, 34, 33, 41), (48, 33, 54, 38)]


def swing():
    """B: in the air at the end of a swing, one solid teal arc."""
    b, w = Layer(), Layer()
    b.blob("h1", (33, 9), (24, 5), (16, 7), (9, 4), (2, 9), (9, 13), (14, 18), (22, 17), (30, 20))
    b.blob("h2", (32, 9), (24, 6), (16, 8), (8, 6), (13, 12), (21, 13), (30, 15)); b.limb("h3", (29, 9, 1.4), (22, 8.5, 1.6), (15, 9, .8)); b.limb("h0", (30, 17, 1.2), (22, 15, 1.2), (14, 14, .7))
    b.blob("c0", (28, 32), (22, 42), (20, 52), (28, 48), (36, 52), (40, 44), (38, 35))
    b.limb("d1", (32, 36, 6), (27, 44, 4), (18, 47, 3)); b.poly("d0", (19, 45), (18, 49), (13, 50), (12, 47), (16, 46))
    b.limb("d1", (35, 36, 7), (39, 45, 4.6), (37, 53, 3.2)); b.poly("d1", (35, 52), (39, 52), (40, 57), (38, 60), (36, 57)); b.limb("d2", (37, 38, 1.4), (40, 45, 1.4), (38, 51, 1)); b.px("g1", (36, 50), (37, 50), (38, 50), (39, 50))
    b.poly("c1", (30, 28), (22, 33), (15, 42), (5, 47), (13, 48), (11, 54), (19, 50), (23, 55), (28, 45), (33, 38))
    b.poly("c2", (30, 29), (23, 34), (16, 42), (10, 46), (18, 45), (26, 38), (32, 35)); b.limb("c3", (29, 31, 1), (24, 35, 1.4), (18, 42, .7))
    b.poly("c1", (37, 34), (42, 40), (49, 44), (46, 47), (48, 52), (42, 48), (38, 42))
    b.poly("i2", (33, 34), (37, 34), (36, 41), (32, 48), (33, 41)); b.px("i1", (35, 40), (34, 42), (36, 37))
    b.poly("c1", (30, 20), (39, 20), (39, 25), (37, 30), (38, 36), (29, 36), (31, 30)); b.poly("i2", (36, 21), (39, 21), (38, 27), (36, 27)); b.poly("d1", (32, 29), (38, 29), (38, 33), (31, 33)); b.px("g2", (36, 31), (37, 31))
    lantern(b, 39, 37)
    b.poly("c2", (33, 17), (30, 13), (29, 19), (34, 22), (39, 20)); b.px("g1", (30, 14), (30, 15), (29, 17), (30, 19), (32, 21), (34, 22))
    head(b, 32, 5); bow(b, 32, 9)
    b.limb("c1", (38, 23, 4), (42, 28, 3.4), (46, 30, 3)); b.limb("c2", (33, 24, 5), (37, 31, 4), (44, 32, 3.4)); b.px("g1", (44, 30), (44, 31), (44, 32), (44, 33))
    b.blob("d1", (28, 20), (34, 19), (36, 23), (34, 27), (28, 27)); b.limb("g1", (28, 27.5, 1), (35, 26.5, 1)); b.px("d2", (30, 21), (31, 21), (32, 21), (30, 22)); b.px("g2", (32, 23))
    b.blob("s2", (45, 30), (48, 29.5), (48.5, 32), (45, 33.5)); b.px("s1", (47, 32), (48, 31))
    b.rim()
    # one arc: broad behind the blade, a thin point where the swing began
    out = [(-6, 40), (2, 52), (16, 62), (36, 67), (56, 65), (72, 57), (81, 45)]
    w.fill("t0", curve(out, False) + curve([(74, 44), (62, 53), (48, 57), (33, 58), (15, 55), (2, 48)], False))
    w.fill("t1", curve(out, False) + curve([(76, 46), (66, 55), (52, 60), (35, 61.5), (15, 57.5), (1, 49)], False))
    w.fill("t2", curve(out, False) + curve([(78, 46.5), (69, 57), (54, 62), (36, 64), (15, 59.5), (0, 49.5)], False), "t")
    w.limb("d2", (43, 32, 2), (72, 38, 2)); w.px("g1", (58, 34), (58, 35))
    w.blob("w1", (73, 36), (84, 38), (89, 47), (86, 58), (76, 66), (81, 56), (81, 47), (73, 42))
    w.blob("w2", (74, 42), (80, 46), (82, 54), (76, 66), (79, 56), (78, 47)); w.poly("w0", (72, 36), (75, 29), (76, 36))
    w.poly("g1", (70, 35), (75, 36), (75, 42), (69, 41)); w.px("g2", (71, 36), (71, 37))
    w.rim("t"); return b, w, [(45, 28, 50, 35)]


def stand():
    """C: standing, calm, scythe over the shoulder."""
    b, w = Layer(), Layer()
    b.blob("h1", (35, 8), (28, 9), (25, 16), (20, 21), (20, 28), (14, 34), (13, 41), (6, 46), (15, 46), (21, 43), (26, 36), (30, 27), (34, 20))
    b.blob("h2", (34, 8), (29, 10), (26, 17), (22, 22), (22, 28), (17, 34), (15, 41), (20, 37), (24, 31), (27, 24), (32, 16)); b.limb("h3", (29, 13, 1.4), (25, 21, 1.6), (22, 30, .8)); b.limb("h0", (31, 23, 1.2), (26, 32, 1.4), (20, 40, .8))
    b.blob("c0", (32, 33), (27, 44), (26, 53), (34, 49), (43, 52), (42, 42), (39, 34))
    b.limb("d0", (37, 36, 5), (39, 47, 3.6), (41, 58, 3)); b.poly("d0", (39, 57), (43, 57), (46, 60), (46, 62), (39, 62))
    b.limb("d1", (34, 36, 6), (34, 47, 4), (32, 58, 3.4)); b.poly("d1", (30, 57), (34, 57), (37, 60), (37, 62), (30, 62)); b.limb("d2", (35, 38, 1.2), (35, 46, 1.4), (33, 56, 1)); b.px("g1", (32, 49), (33, 49), (34, 49), (35, 49))
    b.poly("c1", (32, 29), (28, 38), (22, 47), (15, 54), (22, 53), (21, 59), (27, 53), (30, 56), (32, 45), (35, 36))
    b.poly("c2", (32, 30), (28, 39), (23, 47), (18, 53), (25, 49), (30, 41), (34, 35)); b.limb("c3", (31, 33, 1), (28, 40, 1.4), (24, 47, .7))
    b.poly("c1", (38, 34), (41, 41), (47, 49), (44, 50), (46, 56), (41, 52), (39, 44))
    b.poly("i2", (35, 35), (39, 35), (39, 42), (37, 51), (36, 44)); b.px("i1", (38, 38), (38, 40), (38, 42), (37, 45))
    b.poly("c1", (31, 21), (40, 20), (41, 25), (38, 30), (40, 36), (32, 36), (33, 30)); b.poly("i2", (37, 22), (40, 22), (39, 28), (37, 28)); b.poly("d1", (33, 30), (39, 30), (39, 34), (33, 34)); b.px("g2", (37, 32), (38, 32))
    b.limb("c1", (40, 23, 3.6), (43, 29, 3.2), (44, 35, 3.2)); b.px("g1", (43, 35), (44, 35), (45, 35)); b.blob("s2", (43, 36), (46, 36), (46, 39), (43, 39))
    lantern(b, 42, 41); b.px("d2", (44, 39))
    b.poly("c2", (34, 18), (31, 13), (30, 20), (35, 23), (40, 21)); b.px("g1", (31, 14), (31, 15), (30, 17), (30, 19), (32, 21), (34, 23))
    head(b, 33, 6); bow(b, 33, 10)
    b.limb("c2", (32, 24, 5), (31, 31, 4), (39, 30, 3.4)); b.px("g1", (39, 28), (39, 29), (39, 30), (39, 31))
    b.blob("d1", (28, 21), (34, 20), (36, 24), (33, 28), (27, 27)); b.limb("g1", (27, 28, 1), (34, 28, 1)); b.px("d2", (30, 22), (31, 22), (32, 22), (30, 23)); b.px("g2", (31, 24))
    b.blob("s2", (40, 28), (43, 27.5), (43.5, 30.5), (40, 31.5))
    b.rim()
    w.limb("d2", (50, 34, 2), (4, 3, 2)); w.px("g1", (49, 33), (48, 32), (16, 11), (15, 11))
    w.poly("g1", (2, 0), (7, 1), (6, 6), (1, 5)); w.px("g2", (3, 1), (3, 2))
    w.blob("w1", (3, 1), (-7, -1), (-17, 5), (-23, 17), (-23, 31), (-18, 19), (-11, 10), (-3, 6), (2, 6))
    w.blob("w2", (0, 6), (-9, 7), (-16, 14), (-21, 24), (-23, 31), (-19, 19), (-11, 10), (-4, 7)); w.poly("w0", (6, 1), (12, -4), (8, 4))
    w.rim(); return b, w, [(39, 26, 45, 33)], [(24, 5, 36, 26)]


def compose(take):
    b, w, hands, *behind = take()
    full = Image.new("RGBA", (W, H)); top = w.im.copy()
    for x0, y0, x1, y1 in hands + (behind[0] if behind else []):   # hands close over the shaft, shoulder and hair cover it
        for y in range(y0 + OY, y1 + OY):
            for x in range(x0 + OX, x1 + OX):
                if b.im.getpixel((x, y))[3]: top.putpixel((x, y), (0, 0, 0, 0))
    full.alpha_composite(b.im); full.alpha_composite(top)
    box = b.im.getbbox()
    print(take.__name__, "body", box[0] - OX, box[1] - OY, box[2] - OX, box[3] - OY, "colours", len(full.getcolors(999)) - 1)
    return b.im.crop((OX, OY, OX + 64, OY + 64)), top, full


if __name__ == "__main__":
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGB", (3 * W * 5, H * 5), (74, 76, 92))
    for i, take in enumerate((advance, swing, stand)):
        body, weapon, full = compose(take)
        body.save(out / (take.__name__ + "_body.png")); weapon.save(out / (take.__name__ + "_weapon.png")); full.save(out / (take.__name__ + ".png"))
        im = full.resize((W * 5, H * 5), 0); sheet.paste(im, (i * W * 5, 0), im)
    sheet.save(out / "view.png")
    zoom = Image.new("RGB", (3 * 64 * 10, 64 * 10), (74, 76, 92))
    for i, t in enumerate(("advance", "swing", "stand")):
        im = Image.open(out / (t + ".png")).crop((OX, OY, OX + 64, OY + 64)).resize((640, 640), 0); zoom.paste(im, (i * 640, 0), im)
    zoom.save(out / "zoom.png")
