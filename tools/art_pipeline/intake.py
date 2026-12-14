"""Intake, validation and side-by-side comparison for generated character art.

Provider-agnostic: images can come from ChatGPT (manual download), an API, or ComfyUI.
File name convention: <character>_<ID>_<provider>[_<model>]_v<N>.png, e.g. seris_P3_chatgpt_v2.png.

Usage:
  python tools/art_pipeline/intake.py <files-or-folders...> --character seris [--provider chatgpt] [--round r1]
  python tools/art_pipeline/intake.py --compare --character seris --round r1
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
from datetime import datetime, timezone
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[2]
PROVIDERS = json.loads((Path(__file__).parent / "providers.json").read_text())
NAME_RE = re.compile(r"^(?P<char>[a-z0-9]+)_(?P<id>[A-Z]+\d+[a-z]?)_(?P<prov>[a-z0-9\-]+)(?:_(?P<model>[a-z0-9.\-]+))?_v(?P<ver>\d+)$")
# Asset types per ID prefix: A concept, B portrait, C sprite, R1 turnaround, R2 expressions, R3 sprite facings, R4 parts.
TYPE_RULES = {
    "A": {"min_side": 1000, "aspect": (0.55, 0.8), "alpha": False},
    "B": {"min_side": 1000, "aspect": (0.75, 1.34), "alpha": False},
    "C": {"min_side": 1000, "aspect": (0.55, 0.8), "alpha": True},
    "T": {"min_side": 1000, "aspect": (1.3, 1.7), "alpha": False},  # turnaround sheet
    "E": {"min_side": 1000, "aspect": (0.75, 1.34), "alpha": False},  # expression sheet
}
SPRITE_IDS = {"P8": "C", "P9": "C", "P7": "B", "R1": "T", "R2": "E", "R3": "C", "R4": "C", "R5": "T", "R6": "T", "R7": "B"}


def gen_dir(character: str) -> Path:
    d = ROOT / "game/assets/characters" / character / "source/gen"
    d.mkdir(parents=True, exist_ok=True)
    gdignore = d.parent / ".gdignore"
    if not gdignore.exists():
        gdignore.write_text("")
    return d


def asset_type(asset_id: str) -> str:
    return SPRITE_IDS.get(asset_id.rstrip("abcdefghijklmnopqrstuvwxyz"), "A")


def key_background(img: Image.Image, tol: int = 18) -> tuple[Image.Image, float]:
    """Flood-fill flat background from the four corners into alpha. Returns image and keyed fraction."""
    rgba = img.convert("RGBA")
    arr = np.asarray(rgba).astype(np.int16)
    h, w = arr.shape[:2]
    mask = np.zeros((h, w), bool)
    for cy, cx in ((0, 0), (0, w - 1), (h - 1, 0), (h - 1, w - 1)):
        ref = arr[cy, cx, :3]
        close = np.all(np.abs(arr[:, :, :3] - ref) <= tol, axis=2)
        # connected region from the corner (simple scanline BFS)
        seen = np.zeros_like(close)
        stack = [(cy, cx)]
        while stack:
            y, x = stack.pop()
            if y < 0 or x < 0 or y >= h or x >= w or seen[y, x] or not close[y, x]:
                continue
            x0 = x
            while x0 > 0 and close[y, x0 - 1] and not seen[y, x0 - 1]:
                x0 -= 1
            x1 = x
            while x1 < w - 1 and close[y, x1 + 1] and not seen[y, x1 + 1]:
                x1 += 1
            seen[y, x0:x1 + 1] = True
            for ny in (y - 1, y + 1):
                if 0 <= ny < h:
                    for nx in range(x0, x1 + 1):
                        if close[ny, nx] and not seen[ny, nx]:
                            stack.append((ny, nx))
        mask |= seen
    out = np.asarray(rgba).copy()
    out[mask, 3] = 0
    return Image.fromarray(out), float(mask.mean())


def _shift(a: np.ndarray, dy: int, dx: int) -> np.ndarray:
    out = np.zeros_like(a)
    h, w = a.shape[:2]
    out[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = a[max(-dy, 0):h + min(-dy, 0), max(-dx, 0):w + min(-dx, 0)]
    return out


def defringe(arr: np.ndarray, passes: int = 2, jump: int = 60) -> tuple[np.ndarray, float]:
    """Choke the light rim that generators leave outside the dark line art.

    Outer pixels (next to transparency) that are much brighter than the darkest solid pixel around them
    sit outside the outline: they read as a pale halo on dark tiles. Make them transparent, at most
    `passes` pixels deep, so the line art itself stays. Returns the array and the removed fraction.
    """
    out = arr.copy()
    al = out[:, :, 3]
    lum = out[:, :, :3].astype(np.int32) @ np.array([299, 587, 114]) // 1000
    removed = np.zeros(al.shape, bool)
    for _ in range(passes):
        t = al == 0
        near_t = np.zeros_like(t)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            near_t |= _shift(t, dy, dx)
        dark = np.full(lum.shape, 255, np.int32)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dy or dx:
                    nl = _shift(np.where(al > 0, lum, 255), dy, dx)
                    nl[_shift(al == 0, dy, dx) | (_shift(np.ones_like(t), dy, dx) == 0)] = 255
                    dark = np.minimum(dark, nl)
        rim = (al > 0) & near_t & (lum > dark + jump)
        if not rim.any():
            break
        al[rim] = 0
        removed |= rim
    return out, float(removed.mean())


def validate(path: Path, asset_id: str) -> tuple[dict, Image.Image]:
    img = Image.open(path)
    t = asset_type(asset_id)
    rule = TYPE_RULES[t]
    w, h = img.size
    checks: dict[str, object] = {"type": t, "size": f"{w}x{h}"}
    checks["min_side_ok"] = min(w, h) >= rule["min_side"]
    aspect = w / h
    checks["aspect_ok"] = rule["aspect"][0] <= aspect <= rule["aspect"][1]
    has_alpha = img.mode in ("RGBA", "LA") and np.asarray(img.convert("RGBA"))[:, :, 3].min() < 255
    keyed = img.convert("RGBA")
    if not has_alpha:
        keyed, frac = key_background(img)
        checks["bg_keyed_fraction"] = round(frac, 3)
        checks["bg_flat_ok"] = frac > 0.15
    checks["alpha_native"] = bool(has_alpha)
    if rule["alpha"]:
        checks["alpha_ok"] = bool(has_alpha) or checks.get("bg_flat_ok", False)
    if has_alpha:
        # Generators often add a soft dark glow/halo with low alpha around the figure: strip it.
        arr = np.asarray(keyed).copy()
        al = arr[:, :, 3]
        halo = (al > 0) & (al < 96)
        checks["halo_fraction"] = round(float(halo.mean()), 3)
        al[al < 96] = 0
        al[al >= 240] = 255
        arr, frac = defringe(arr)
        checks["defringe_fraction"] = round(frac, 4)
        keyed = Image.fromarray(arr)
    a = np.asarray(keyed)[:, :, 3] > 0
    edge = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
    checks["not_clipped"] = bool(edge.mean() < 0.02) if t not in ("B", "E") else True
    checks["pass"] = all(v for k, v in checks.items() if k.endswith("_ok") or k == "not_clipped")
    return checks, keyed


def intake(paths: list[Path], character: str, provider: str | None, round_id: str) -> None:
    out = gen_dir(character)
    manifest_path = out / "manifest.json"
    manifest = json.loads(manifest_path.read_text()) if manifest_path.exists() else {"assets": []}
    files = [p for x in paths for p in (sorted(x.glob("*.png")) if x.is_dir() else [x])]
    for f in files:
        m = NAME_RE.match(f.stem)
        if not m or m["char"] != character:
            print(f"SKIP {f.name}: name must be {character}_<ID>_<provider>_v<N>.png")
            continue
        prov = provider or m["prov"]
        reg = PROVIDERS.get(prov) or PROVIDERS.get(f"vercel:{m['model']}") or {}
        digest = hashlib.sha256(f.read_bytes()).hexdigest()
        if any(a["sha256"] == digest for a in manifest["assets"]):
            print(f"DUP  {f.name}")
            continue
        dest = out / m["id"]
        dest.mkdir(exist_ok=True)
        shutil.copy2(f, dest / f.name)
        checks, keyed = validate(f, m["id"])
        keyed.save(dest / f"{f.stem}_alpha.png")
        entry = {
            "file": f"{m['id']}/{f.name}", "id": m["id"], "version": int(m["ver"]), "round": round_id,
            "provider": prov, "model": reg.get("model", m["model"] or "unknown"),
            "cost_usd": reg.get("cost_per_image"), "sha256": digest,
            "imported": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "checks": checks, "scores": {}, "status": "pending-review",
        }
        manifest["assets"].append(entry)
        print(f"{'OK  ' if checks['pass'] else 'FAIL'} {f.name} {checks}")
    manifest_path.write_text(json.dumps(manifest, indent=2))


def _font(size: int):
    for name in ("DejaVuSans.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", "arial.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def compare(character: str, round_id: str) -> Path:
    out = gen_dir(character)
    manifest = json.loads((out / "manifest.json").read_text())
    assets = [a for a in manifest["assets"] if a["round"] == round_id]
    if not assets:
        raise SystemExit(f"no assets for round {round_id}")
    cell_w, img_h, sil_h = 420, 620, 140
    cols = min(4, len(assets))
    rows = (len(assets) + cols - 1) // cols
    cell_h = img_h + sil_h + 110
    sheet = Image.new("RGB", (cols * cell_w, rows * cell_h), (28, 26, 30))
    draw = ImageDraw.Draw(sheet)
    f_big, f_small = _font(22), _font(15)
    for i, a in enumerate(sorted(assets, key=lambda a: (a["id"], a["version"]))):
        x, y = (i % cols) * cell_w, (i // cols) * cell_h
        stem = Path(a["file"]).stem
        img = Image.open(out / a["id"] / f"{stem}_alpha.png").convert("RGBA")
        bbox = img.getbbox() or (0, 0, *img.size)
        img = img.crop(bbox)
        fit = ImageOps.contain(img, (cell_w - 20, img_h - 10))
        bg = Image.new("RGBA", fit.size, (70, 68, 74, 255))
        bg.alpha_composite(fit)
        sheet.paste(bg.convert("RGB"), (x + (cell_w - fit.width) // 2, y + 8))
        # readability strip: black silhouette and greyscale at camera size
        small = ImageOps.contain(img, (sil_h, sil_h))
        sil = Image.new("RGBA", small.size, (0, 0, 0, 0))
        sil.paste((0, 0, 0, 255), mask=small.split()[3])
        strip = Image.new("RGBA", (small.width * 2 + 20, sil_h), (150, 146, 140, 255))
        strip.alpha_composite(sil, (0, 0))
        g = small.split()[3]
        strip.paste(ImageOps.grayscale(small.convert("RGB")).convert("RGBA"), (small.width + 20, 0), mask=g)
        sheet.paste(strip.convert("RGB"), (x + 10, y + img_h + 8))
        cost = "plan-included" if a["cost_usd"] == 0 else (f"${a['cost_usd']:.3f}" if a["cost_usd"] else "cost: measure")
        status = "checks OK" if a["checks"]["pass"] else "checks FAIL"
        score = a["scores"].get("average")
        ty = y + img_h + sil_h + 14
        draw.text((x + 10, ty), f"{a['id']} v{a['version']}  {status}", fill=(235, 225, 210), font=f_big)
        draw.text((x + 10, ty + 30), f"{a['provider']} / {a['model']}", fill=(190, 185, 180), font=f_small)
        draw.text((x + 10, ty + 50), f"{cost}  {a['checks']['size']}  score: {score if score else 'pending'}",
                  fill=(190, 185, 180), font=f_small)
    path = out / f"compare_{round_id}.png"
    sheet.save(path)
    print(path)
    return path


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="*", type=Path)
    ap.add_argument("--character", required=True)
    ap.add_argument("--provider")
    ap.add_argument("--round", default="r1")
    ap.add_argument("--compare", action="store_true")
    args = ap.parse_args()
    if args.paths:
        intake(args.paths, args.character, args.provider, args.round)
    if args.compare or args.paths:
        compare(args.character, args.round)


if __name__ == "__main__":
    main()
