"""Pixel-art test tools (thread "Test Seris as pixel art sprite", 2026-12-14).

baseline: downscale + palette-quantise the approved 4-facing Seris art into pixel sprites, with crude
          idle (breathing) and walk (leg lift + bob) frames made by shifting pixel rows. Not hand-drawn.
slice:    cut an AI-generated sprite sheet (sprites on a flat key colour, rows = animations) into frames,
          snap it to its real pixel grid, align every frame on one ground line and write sheet.json.

Output is a folder the Art Lab reads with `-- --pixel=<dir>` (see SpriteQuad._setup_pixel).
"""
import argparse
import json
import os

import numpy as np
from PIL import Image

FACINGS = {"front_right": "seris_R4a_chatgpt_v1.png", "front_left": "seris_R4b_chatgpt_v2.png",
           "back_right": "seris_R4c_chatgpt_v2.png", "back_left": "seris_R4d_retouch_v1.png"}


# --- baseline -------------------------------------------------------------------------------------

def _load_cut(path):
    a = np.array(Image.open(path).convert("RGBA"))
    a[..., 3] = np.where(a[..., 3] > 128, 255, 0)
    im = Image.fromarray(a)
    return im.crop(im.getbbox())


def _pixelize(im, h, palette):
    w = round(im.width * h / im.height)
    a = np.array(im).astype(np.float32)
    al = a[..., 3:4] / 255
    pm = Image.fromarray(np.concatenate([a[..., :3] * al, a[..., 3:]], -1).astype(np.uint8))
    sm = np.array(pm.resize((w, h), Image.BOX)).astype(np.float32)  # premultiplied: no dark halo
    alpha = sm[..., 3:4] / 255
    rgb = np.clip(np.where(alpha > 0, sm[..., :3] / np.maximum(alpha, 1e-3), 0), 0, 255).astype(np.uint8)
    q = np.array(Image.fromarray(rgb).quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB"))
    mask = alpha[..., 0] > 0.5
    res = np.zeros((h, w, 4), np.uint8)
    res[..., :3] = q
    res[..., 3] = mask * 255
    inner = np.roll(mask, 1, 0) & np.roll(mask, -1, 0) & np.roll(mask, 1, 1) & np.roll(mask, -1, 1)
    edge = mask & ~inner
    res[edge, :3] = (res[edge, :3] * 0.45).astype(np.uint8)  # 1 px dark outline
    return res


def _shift_rows(a, y0, y1, dy):
    b = a.copy()
    band = a[y0:y1].copy()
    b[y0:y1] = 0
    dst = b[y0 + dy:y1 + dy]
    b[y0 + dy:y1 + dy] = np.where(band[..., 3:4] > 0, band, dst)
    return b


def _legs(a, hip, xc, dl, dr, sx):
    b = a.copy()
    low = a[hip:].copy()
    b[hip:] = 0
    for x0, x1, dy in [(0, xc, dl), (xc, a.shape[1], dr)]:
        part = np.zeros_like(low)
        part[:, x0:x1] = low[:, x0:x1]
        if dy:
            part = np.roll(part, (-dy, sx), (0, 1))
            part[-dy:] = 0
        m = part[..., 3] > 0
        b[hip:][m] = part[m]
    return b


def baseline(src_dir, out, h, colours):
    os.makedirs(out, exist_ok=True)
    ims = {k: _load_cut(os.path.join(src_dir, v)) for k, v in FACINGS.items()}
    strip = Image.new("RGB", (sum(i.width for i in ims.values()), max(i.height for i in ims.values())))
    x = 0
    for i in ims.values():
        strip.paste(i, (x, 0), i)
        x += i.width
    palette = strip.resize((strip.width // 8, strip.height // 8)).quantize(colours, method=Image.Quantize.MEDIANCUT)
    meta = {"source": "baseline: approved R4a-d art, downscaled + quantised", "pixel_height": h,
            "fps": {"idle": 5, "run": 9}, "facings": {}}
    for facing, im in ims.items():
        a = np.zeros((h + 4, 0, 4), np.uint8)
        p = _pixelize(im, h, palette)
        a = np.zeros((h + 4, p.shape[1] + 8, 4), np.uint8)
        a[4:, 4:-4] = p
        ys, xs = np.nonzero(a[..., 3])
        top, bot = ys.min(), ys.max()
        waist, hip = top + int((bot - top) * 0.42), top + int((bot - top) * 0.62)
        xc = int(np.median(xs[ys > bot - 8]))
        frames = {"idle": [], "run": []}
        for i, d in enumerate([0, 1, 1, 0]):
            name = f"{facing}_idle_{i}.png"
            Image.fromarray(_shift_rows(a, 0, waist, d) if d else a).save(os.path.join(out, name))
            frames["idle"].append(name)
        step = 1 if facing.endswith("right") else -1
        for i, (dl, dr, bob) in enumerate([(0, 0, 1), (3, 0, 0), (2, 0, 0), (0, 0, 1), (0, 3, 0), (0, 2, 0)]):
            fr = _legs(a, hip, xc, dl, dr, step)
            if bob:
                fr = _shift_rows(fr, 0, hip, 1)
            name = f"{facing}_run_{i}.png"
            Image.fromarray(fr).save(os.path.join(out, name))
            frames["run"].append(name)
        meta["facings"][facing] = frames
    with open(os.path.join(out, "sheet.json"), "w") as f:
        json.dump(meta, f, indent=1)


# --- slice an AI sheet ----------------------------------------------------------------------------

def _key_mask(rgb, key, tol):
    return np.abs(rgb.astype(int) - np.array(key)).max(-1) > tol


def _runs(profile, min_gap):
    """[start, end) spans where profile > 0, merging gaps shorter than min_gap."""
    spans, start, gap = [], None, 0
    for i, v in enumerate(profile):
        if v > 0:
            if start is None:
                start = i
            gap = 0
        elif start is not None:
            gap += 1
            if gap >= min_gap:
                spans.append((start, i - gap + 1))
                start, gap = None, 0
    if start is not None:
        spans.append((start, len(profile) - gap))
    return spans


def _grid_size(mask):
    """Estimate the fake-pixel size of an upscaled pixel-art image from run lengths of the alpha edge."""
    lengths = []
    for row in mask[:: max(1, mask.shape[0] // 200)]:
        d = np.flatnonzero(np.diff(row.astype(np.int8)))
        lengths += list(np.diff(d))
    lengths = [v for v in lengths if 1 < v < 40]
    if not lengths:
        return 1.0
    return float(np.percentile(lengths, 10))


def slice_sheet(sheet, out, facing, anims, fps, key, tol, pixel, fill=()):
    os.makedirs(out, exist_ok=True)
    im = Image.open(sheet).convert("RGB")
    rgb = np.array(im)
    mask = _key_mask(rgb, key, tol)
    rows = [r for r in _runs(mask.sum(1), 6) if r[1] - r[0] > 40]
    if len(rows) != len(anims):
        raise SystemExit(f"found {len(rows)} sprite rows, expected {len(anims)} ({anims})")
    px = pixel or _grid_size(mask)
    print(f"fake pixel size ~{px:.2f} source px")
    meta_path = os.path.join(out, "sheet.json")
    meta = json.load(open(meta_path)) if os.path.exists(meta_path) else {"facings": {}}
    meta.update({"source": f"sliced from {os.path.basename(sheet)}", "fps": fps})
    frames_by_anim = {}
    cells = []
    for (y0, y1), anim in zip(rows, anims):
        cols = [c for c in _runs(mask[y0:y1].sum(0), 6) if c[1] - c[0] > 20]
        frames_by_anim[anim] = [(x0, y0, x1, y1) for x0, x1 in cols]
        cells += frames_by_anim[anim]
    # common cell: tallest sprite and widest sprite, feet on the bottom, centred on the sprite's mass
    hmax = max(_bbox(mask, c)[3] - _bbox(mask, c)[1] for c in cells)
    wmax = max(_bbox(mask, c)[2] - _bbox(mask, c)[0] for c in cells)
    out_h = round(hmax / px) + 2
    out_w = round(wmax / px) * 2  # room for the foot anchor to sit in the middle
    meta["pixel_height"] = out_h - 2
    meta["facings"][facing] = {}
    alpha = np.dstack([rgb, (mask * 255).astype(np.uint8)])
    for anim, cs in frames_by_anim.items():
        meta["facings"][facing][anim] = []
        for i, c in enumerate(cs):
            x0, y0, x1, y1 = _bbox(mask, c)
            crop = Image.fromarray(alpha[y0:y1, x0:x1])
            w, h = round((x1 - x0) / px), round((y1 - y0) / px)
            small = np.array(crop.resize((w, h), Image.NEAREST))
            small[..., 3] = np.where(small[..., 3] > 127, 255, 0)
            # defringe: drop leftover key-coloured pixels (magenta-ish) on the sprite
            r, g, b = (small[..., k].astype(int) for k in range(3))
            fringe = (np.abs(r - key[0]) + np.abs(g - key[1]) + np.abs(b - key[2])) < 260
            small[fringe & (g < np.minimum(r, b) - 60), 3] = 0
            # magenta-tinted shadow lines AI sheets draw under the feet: strong red+blue over green, r close to b
            small[(r - g > 45) & (b - g > 45) & (np.abs(r - b) < 70), 3] = 0
            # anchor on the feet (lowest rows), not the bbox, so hair and coat sway do not make the body jitter
            ys, xs = np.nonzero(small[..., 3])
            foot_x = int(round(xs[ys >= ys.max() - max(3, h // 12)].mean()))
            canvas = np.zeros((out_h, out_w, 4), np.uint8)
            cx = min(max(out_w // 2 - foot_x, 0), out_w - w)
            canvas[out_h - 1 - h:out_h - 1, cx:cx + w] = small
            name = f"{facing}_{anim}_{i}.png"
            Image.fromarray(canvas).save(os.path.join(out, name))
            meta["facings"][facing][anim].append(name)
    for other in fill:  # test only: show this facing where no sheet exists yet (never mirrored)
        meta["facings"].setdefault(other, meta["facings"][facing])
    with open(meta_path, "w") as f:
        json.dump(meta, f, indent=1)
    print(f"{sum(len(v) for v in frames_by_anim.values())} frames, cell {out_w}x{out_h}")


def _bbox(mask, cell):
    x0, y0, x1, y1 = cell
    ys, xs = np.nonzero(mask[y0:y1, x0:x1])
    return x0 + xs.min(), y0 + ys.min(), x0 + xs.max() + 1, y0 + ys.max() + 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("baseline")
    b.add_argument("--src", required=True, help="folder with the approved R4a-d PNGs")
    b.add_argument("--out", required=True)
    b.add_argument("--height", type=int, default=128)
    b.add_argument("--colours", type=int, default=40)
    s = sub.add_parser("slice")
    s.add_argument("sheet")
    s.add_argument("--out", required=True)
    s.add_argument("--facing", default="front_right", help="the facing this sheet shows")
    s.add_argument("--anims", default="idle,run", help="animation name per sprite row, top to bottom")
    s.add_argument("--fps", default="idle=5,run=9")
    s.add_argument("--key", default="255,0,255", help="background key colour")
    s.add_argument("--tol", type=int, default=90)
    s.add_argument("--fill", default="", help="comma list of facings to fill with this one until they are drawn")
    s.add_argument("--pixel", type=float, default=0.0, help="fake-pixel size in source px (0 = estimate)")
    a = ap.parse_args()
    if a.cmd == "baseline":
        baseline(a.src, a.out, a.height, a.colours)
    else:
        fps = {k: int(v) for k, v in (p.split("=") for p in a.fps.split(","))}
        slice_sheet(a.sheet, a.out, a.facing, a.anims.split(","), fps,
                    tuple(int(v) for v in a.key.split(",")), a.tol, a.pixel,
                    [f for f in a.fill.split(",") if f])


if __name__ == "__main__":
    main()
