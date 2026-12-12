"""Builds the character concept sheet (turnaround, weapon forms, key poses, portrait, palette, notes).

Inputs are real outputs of the pipeline, not separate paintings: poses rendered from the in-game rig by
tests/art_pose.gd and the portrait SVG. Usage:
  python tools/art_pipeline/concept_sheet.py --poses /abs/poses_dir --portrait /abs/portrait.png --out /abs/sheet.png
"""
from __future__ import annotations

import argparse
import os
import subprocess
import tempfile

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
PALETTE = [("Ash hair", "#c9c6d3"), ("Oxblood coat", "#5a1a26"), ("Blackened steel", "#3d3d4b"), ("Grave gold", "#c39a45"),
           ("Bone tabard", "#d9d2c0"), ("Soul flame", "#7ff5e4"), ("Night leather", "#1c1720"), ("Amber eyes", "#e2a63a")]


def trim(src: str, dst: str) -> None:
    im = Image.open(src).convert("RGBA")
    im.crop(im.getchannel("A").getbbox()).save(dst)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--poses", required=True)
    ap.add_argument("--portrait", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    tmp = tempfile.mkdtemp()
    names = ["front", "front_l", "back", "back_l", "light", "heavy", "dodge", "hurt", "special", "reaper", "run"]
    for n in names:
        trim(os.path.join(a.poses, n + ".png"), os.path.join(tmp, n + ".png"))
    img = lambda n, h: f'<img src="{os.path.join(tmp, n + ".png")}" style="height:{h}px">'
    turn = "".join(f'<figure>{img(n, 500)}<figcaption>{c}</figcaption></figure>' for n, c in
                   [("front", "Front 3/4 R"), ("front_l", "Front 3/4 L (mirror)"), ("back", "Back 3/4 R"), ("back_l", "Back 3/4 L (mirror)")])
    poses = "".join(f'<figure>{img(n, 215)}<figcaption>{c}</figcaption></figure>' for n, c in
                    [("run", "Run"), ("light", "Light: overhead cut"), ("heavy", "Heavy: reaper sweep"), ("dodge", "Dodge"),
                     ("hurt", "Hurt"), ("special", "Last Rite")])
    swatches = "".join(f'<div class="sw"><span style="background:{c}"></span>{n}<br><code>{c}</code></div>' for n, c in PALETTE)
    html = f"""<html><head><style>
body {{ margin:0; width:2400px; height:1350px; background: radial-gradient(circle at 30% 40%, #1b1a24, #0b0a0f 70%);
  color:#d9d2c0; font-family: Georgia, 'DejaVu Serif', serif; }}
h1 {{ margin:0; font-size:54px; letter-spacing:6px; color:#e8dfc8; font-weight:normal; }}
h2 {{ margin:0 0 6px; font-size:18px; letter-spacing:4px; color:#c39a45; font-weight:normal; text-transform:uppercase; }}
.top {{ padding:34px 50px 10px; border-bottom:1px solid #c39a4566; display:flex; justify-content:space-between; align-items:flex-end; }}
.sub {{ font-style:italic; font-size:22px; color:#a39a85; }}
.grid {{ display:grid; grid-template-columns: 1120px 560px 560px; gap:26px; padding:22px 50px; }}
.row {{ display:flex; align-items:flex-end; gap:22px; flex-wrap:nowrap; overflow:hidden; }}
figure {{ margin:0; text-align:center; }} figcaption {{ font-size:15px; color:#a39a85; margin-top:4px; letter-spacing:1px; }}
.box {{ border:1px solid #c39a4544; padding:16px; background:#0e0d1388; }}
.sw {{ display:inline-block; width:120px; font-size:13px; margin:6px 4px; }}
.sw span {{ display:block; height:34px; border:1px solid #000; margin-bottom:4px; }}
p {{ font-size:16px; line-height:1.45; margin:6px 0; }} code {{ color:#8f8aa5; font-size:12px; }}
.note {{ font-size:13px; color:#8f8aa5; }}
</style></head><body>
<div class="top"><div><h1>SERIS VAUN</h1><div class="sub">The Lantern Warden &mdash; executioner of the Drowned Chapel</div></div>
<div class="note">Original IP &middot; Art Lab draft v0.1 &middot; vector layers drawn by Claude for pipeline proof, not final art</div></div>
<div class="grid">
  <div><h2>In-game turnaround (4 facings from 2 authored views)</h2><div class="box row">{turn}</div>
       <h2 style="margin-top:18px">Key poses from the rig</h2><div class="box row">{poses}</div></div>
  <div><h2>Portrait</h2><div class="box"><img src="{a.portrait}" style="width:526px"></div>
       <h2 style="margin-top:14px">Palette</h2><div class="box">{swatches}</div></div>
  <div><h2>Vigil, the transforming blade</h2><div class="box row" style="justify-content:center">
       <figure>{img('front', 300)}<figcaption>Blade form</figcaption></figure><figure>{img('reaper', 300)}<figcaption>Reaper form</figcaption></figure></div>
       <p class="note">The single-edged blade folds 90&deg; at its hinge and a telescoping haft slides from the pommel: sword for quick cuts, reaper for wide sweeps and the Last Rite.</p>
       <h2 style="margin-top:14px">Character</h2><div class="box">
       <p>Last of the wardens who kept the bells of a chapel the sea swallowed. She carries one stolen soul in her lantern and will not say whose.</p>
       <p>Shape language: tall vertical silhouette, long coat and torn cape, one heavy pauldron on the blade arm. Warm oxblood and gold against cold steel; the only cyan is the soul flame, reserved for her abilities.</p>
       <p class="note">Proportions ~7 heads (adult, not chibi). Light from upper left baked in the layers; the engine adds scene light, shadow and rim.</p></div></div>
</div></body></html>"""
    page = os.path.join(tmp, "sheet.html")
    with open(page, "w", encoding="utf-8") as f:
        f.write(html)
    subprocess.run(["node", os.path.join(HERE, "render_html.js"), page, a.out, "2400", "1350"], check=True)
    print("wrote", a.out)


if __name__ == "__main__":
    main()
