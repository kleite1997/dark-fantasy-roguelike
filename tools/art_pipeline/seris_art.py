"""Seris Vaun, the Lantern Warden: layered vector source art (draft, pipeline proof).

Writes one SVG per view into game/assets/characters/seris/source/. Every rig part is a <g id="part_NAME">
drawn in place on a shared 600x820 canvas (front three-quarter view facing screen right), exactly like a
layered PSD: build_parts.py renders each group alone and crops it, so painted or AI-generated layers can
replace these files later without touching the rig or the game code.

Style rules (Art Bible draft): dark warm line (#1a1016), flat base + one shadow tone + sparse highlight,
light from the upper left, palette below. Run: python tools/art_pipeline/seris_art.py
"""
from __future__ import annotations

import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game", "assets", "characters", "seris", "source")

W, H = 600, 820
OL = "#1a1016"
P = {
    "hair": "#c9c6d3", "hair_sh": "#8f8aa5", "hair_dk": "#6c6784", "hair_hi": "#f1eef8",
    "skin": "#f2dcd0", "skin_sh": "#d3a597", "lip": "#b9756c",
    "eye": "#e2a63a", "eye_dk": "#9b5a17",
    "coat": "#5a1a26", "coat_sh": "#33101a", "coat_hi": "#7d2a37", "coat_in": "#3a0f18",
    "steel": "#3d3d4b", "steel_sh": "#24242e", "steel_hi": "#9a9aae",
    "gold": "#c39a45", "gold_sh": "#7d5e22",
    "leather": "#3b2a22", "leather_sh": "#22160f",
    "cloth": "#d9d2c0", "cloth_sh": "#a39a85",
    "pants": "#221c27", "pants_sh": "#141018",
    "boot": "#1c1720", "boot_hi": "#4a4252",
    "cape": "#2a2630", "cape_sh": "#18151d", "cape_hi": "#3e3946",
    "soul": "#7ff5e4", "soul_dk": "#1f9c94",
}

_uid = 0


def shape(d: str, fill: str, shades: list[tuple[str, str]] = (), lines: list[str] = (), ol: float = 2.6,
          line_color: str = OL, line_w: float = 1.5) -> str:
    """Filled path with clipped cel shading, interior detail lines and an outline on top."""
    global _uid
    _uid += 1
    pid = f"s{_uid}"
    out = [f'<defs><path id="{pid}" d="{d}"/><clipPath id="c{pid}"><use href="#{pid}"/></clipPath></defs>',
           f'<use href="#{pid}" fill="{fill}"/>']
    if shades or lines:
        out.append(f'<g clip-path="url(#c{pid})">')
        for sd, sc in shades:
            out.append(f'<path d="{sd}" fill="{sc}"/>')
        for ld in lines:
            out.append(f'<path d="{ld}" fill="none" stroke="{line_color}" stroke-width="{line_w}" stroke-linecap="round" stroke-linejoin="round"/>')
        out.append("</g>")
    if ol > 0:
        out.append(f'<use href="#{pid}" fill="none" stroke="{OL}" stroke-width="{ol}" stroke-linejoin="round"/>')
    return "\n".join(out)


def line(d: str, color: str = OL, w: float = 1.6) -> str:
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'


def fill(d: str, color: str) -> str:
    return f'<path d="{d}" fill="{color}"/>'


def part(name: str, *body: str) -> str:
    return f'<g id="part_{name}">\n' + "\n".join(body) + "\n</g>"


def svg(*groups: str, extra_defs: str = "") -> str:
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">\n'
            f"<defs>{extra_defs}</defs>\n" + "\n".join(groups) + "\n</svg>\n")


SOUL_DEFS = (
    '<radialGradient id="soulglow" cx="0.5" cy="0.55" r="0.6">'
    f'<stop offset="0" stop-color="#ffffff"/><stop offset="0.35" stop-color="{P["soul"]}"/>'
    f'<stop offset="1" stop-color="{P["soul_dk"]}"/></radialGradient>'
    '<linearGradient id="iris" x1="0" y1="0" x2="0" y2="1">'
    f'<stop offset="0" stop-color="{P["eye_dk"]}"/><stop offset="1" stop-color="#f6d47a"/></linearGradient>'
)

# ---------------------------------------------------------------------------------------------- hair & head

def hair_back() -> str:
    d = ("M262,118 C246,160 242,232 248,300 C252,334 258,356 264,374 L276,346 L286,382 L298,350 "
         "L310,388 L320,350 L334,372 C346,306 348,220 338,136 Z")
    return part("hair_back", shape(d, P["hair_sh"],
                                   shades=[("M300,100 L360,100 L360,400 L316,400 C330,300 326,200 300,100 Z", P["hair_dk"])],
                                   lines=["M272,170 C268,240 272,300 280,340", "M298,180 C296,250 298,310 304,350",
                                          "M320,170 C324,240 324,300 320,340"], line_w=1.2))


def head_front() -> str:
    face = ("M270,112 C262,128 260,150 266,166 C272,178 288,187 305,190 C313,188 319,180 323,168 "
            "C327,156 329,138 327,118 C312,104 284,102 270,112 Z")
    crown = ("M254,152 C246,114 266,86 298,84 C330,84 346,106 340,138 C338,146 334,152 330,156 "
             "C328,138 322,122 306,114 C288,108 272,114 266,126 C262,136 260,146 258,156 Z")
    parts = [
        shape(face, P["skin"], shades=[
            ("M258,112 L292,114 C282,124 277,138 280,152 C283,166 292,178 306,191 L258,191 Z", P["skin_sh"]),
        ]),
        shape("M268,140 C258,137 255,152 259,160 C262,166 266,167 269,164 Z", P["skin_sh"], ol=2),
        # near eye
        fill("M276,146 C279,140 289,139 294,143 L293,152 C287,154 280,153 277,150 Z", "#f4efe9"),
        '<ellipse cx="288" cy="147.5" rx="4.6" ry="6" fill="url(#iris)"/>',
        '<ellipse cx="288.6" cy="148" rx="2" ry="3.1" fill="#2a120a"/>',
        '<circle cx="286.6" cy="145" r="1.4" fill="#ffffff"/>',
        fill("M273,146 C277,137 290,135 297,141 L296,145 C290,140 281,141 276,148 Z", OL),
        line("M279,153 C284,155 290,154 293,152", OL, 1.1),
        # far eye
        fill("M307,145 C310,140 318,140 321,143 L320,150 C316,152 310,151 308,149 Z", "#f4efe9"),
        '<ellipse cx="315.2" cy="146.5" rx="3.3" ry="5.4" fill="url(#iris)"/>',
        '<ellipse cx="315.6" cy="147" rx="1.5" ry="2.8" fill="#2a120a"/>',
        '<circle cx="314.2" cy="144.4" r="1.1" fill="#ffffff"/>',
        fill("M305,144 C309,137 319,136 323,141 L322,144 C318,140 311,140 307,147 Z", OL),
        # brows, nose, mouth, scar
        line("M273,133 C281,128 289,128 296,132", OL, 2.2),
        line("M306,132 C313,128 319,128 324,131", OL, 2.0),
        line("M321,151 L324,160 L319,162", P["skin_sh"], 1.6),
        line("M302,175 C305,173.5 309,173.5 313,175", P["lip"], 1.8),
        line("M279,157 L285,168", "#b5776d", 1.4),
        # hair over the face
        shape(crown, P["hair"], shades=[("M250,150 L280,110 C270,130 266,144 266,156 Z", P["hair_sh"])]),
        fill("M268,102 C284,92 312,92 332,104 L330,110 C312,100 288,100 270,108 Z", P["hair_hi"]),
        shape("M266,108 C276,120 280,132 278,148 C286,132 291,118 292,106 Z", P["hair"],
              shades=[("M266,108 L280,120 L278,150 L270,150 Z", P["hair_sh"])], ol=2),
        shape("M286,103 C296,118 300,132 300,146 C306,130 310,115 308,100 Z", P["hair"],
              shades=[("M300,146 L296,120 L304,118 Z", P["hair_sh"])], ol=2),
        shape("M302,99 C316,112 323,125 327,142 C330,124 327,108 318,96 Z", P["hair"],
              shades=[("M318,120 L327,142 L330,124 Z", P["hair_sh"])], ol=2),
        shape("M262,118 C254,144 256,172 266,200 C271,182 273,160 272,138 Z", P["hair"],
              shades=[("M262,118 L268,120 L266,200 L254,200 Z", P["hair_sh"])], ol=2),
        shape("M327,118 C336,140 339,168 334,192 C330,174 327,154 323,138 Z", P["hair_sh"], ol=2),
    ]
    return part("head", *parts)


def head_back() -> str:
    d = ("M254,152 C246,114 266,86 298,84 C330,84 346,106 340,138 C338,160 332,182 322,200 "
         "C308,206 288,206 276,200 C264,186 256,170 254,152 Z")
    return part("head_back", shape(d, P["hair"], shades=[
        ("M300,84 L350,84 L350,210 L306,210 C322,170 320,120 300,84 Z", P["hair_sh"]),
    ], lines=["M282,120 C276,150 278,178 286,198", "M314,122 C320,150 318,178 312,198"], line_w=1.1),
        fill("M266,104 C284,93 312,93 334,106 L331,113 C312,102 288,102 268,111 Z", P["hair_hi"]),
        line("M262,128 C268,122 274,122 278,128", P["hair_dk"], 1.2))


def portrait_svg() -> str:
    """Bust portrait: the same layers at large scale plus a portrait-only detail layer and painted backdrop."""
    a = arms()
    defs = SOUL_DEFS + (
        '<radialGradient id="bg" cx="0.35" cy="0.75" r="0.9"><stop offset="0" stop-color="#1d4a4c"/>'
        '<stop offset="0.45" stop-color="#151320"/><stop offset="1" stop-color="#07060b"/></radialGradient>'
        '<radialGradient id="warm" cx="0.95" cy="0.2" r="0.6"><stop offset="0" stop-color="#ff9a4a" stop-opacity="0.35"/>'
        '<stop offset="1" stop-color="#ff9a4a" stop-opacity="0"/></radialGradient>'
        '<linearGradient id="vig" x1="0" y1="0" x2="0" y2="1"><stop offset="0.6" stop-color="#000" stop-opacity="0"/>'
        '<stop offset="1" stop-color="#000" stop-opacity="0.7"/></linearGradient>')
    detail = part("portrait_detail",
                  line("M274,104 C284,118 286,130 284,142", P["hair_sh"], 0.8),
                  line("M296,100 C302,114 303,126 301,140", P["hair_sh"], 0.8),
                  line("M312,100 C320,112 324,122 326,132", P["hair_sh"], 0.8),
                  line("M264,128 C262,150 264,172 268,190", P["hair_sh"], 0.7),
                  '<circle cx="289.6" cy="149.6" r="0.7" fill="#ffffff"/>',
                  '<circle cx="316.2" cy="148.8" r="0.55" fill="#ffffff"/>',
                  line("M275,145 L272,142", OL, 0.9), line("M296,141 L299,139", OL, 0.9),
                  line("M321,140 L324,138", OL, 0.8),
                  line("M304,176.5 C306,177.5 309,177.3 311,176.6", "#e8b5aa", 0.7),
                  line("M284,186 C290,191 300,193 306,191", P["skin_sh"], 0.8),
                  f'<ellipse cx="334" cy="437" rx="30" ry="30" fill="{P["soul"]}" opacity="0.18"/>')
    body = [cape(), hair_back(), *a[3:], torso(), *a[:3], head_front(), detail]
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="900" height="1125" viewBox="200 70 200 250">\n'
            f"<defs>{defs}</defs>\n"
            "<style>use[stroke] { stroke-width: 1.3px; }</style>\n"
            '<rect x="200" y="70" width="200" height="250" fill="url(#bg)"/>'
            '<rect x="200" y="70" width="200" height="250" fill="url(#warm)"/>'
            + "\n".join(body) +
            '<rect x="200" y="70" width="200" height="250" fill="url(#vig)"/>'
            '<rect x="203" y="73" width="194" height="244" fill="none" stroke="#c39a45" stroke-width="1.2"/>'
            '<rect x="205.5" y="75.5" width="189" height="239" fill="none" stroke="#c39a45" stroke-width="0.4"/>'
            "\n</svg>\n")


# ---------------------------------------------------------------------------------------------- body

def torso(back: bool = False) -> str:
    coat = ("M266,216 C286,208 318,208 340,216 C346,240 346,262 340,282 C334,302 326,322 324,342 "
            "L276,342 C274,320 268,300 264,280 C260,258 260,236 266,216 Z")
    neck = "M288,178 L285,210 L313,212 L311,182 Z"
    gorget = "M276,204 C290,197 312,197 328,204 L331,219 C312,212 292,212 273,219 Z"
    items = [shape(neck, P["skin"], shades=[("M280,178 L300,178 L298,200 L280,212 Z", P["skin_sh"])], ol=2)]
    items.append(shape(coat, P["coat"], shades=[("M255,210 L284,210 C276,250 278,300 290,345 L255,345 Z", P["coat_sh"])]))
    if back:
        items.append(line("M300,214 L300,342", P["coat_sh"], 2))
        items.append(line("M272,300 C290,306 312,306 332,300", P["coat_sh"], 1.6))
    else:
        plate = "M272,228 C290,222 318,222 336,230 C338,256 334,290 320,318 L290,320 C278,296 270,262 272,228 Z"
        items.append(shape(plate, P["steel"], shades=[
            ("M262,222 L292,222 C286,252 288,290 298,330 L262,330 Z", P["steel_sh"]),
            ("M322,232 C330,250 330,272 324,292 L330,292 C336,272 336,250 330,232 Z", P["steel_hi"]),
        ], lines=["M314,227 C316,262 312,292 306,318"], line_color=P["steel_hi"], line_w=1.2))
        items.append(line("M273,229 C290,223 318,223 335,231", P["gold"], 3))
        items.append(shape("M318,250 C313,257 315,264 318,267 C321,264 323,257 318,250 Z", P["gold"], ol=0))
        items.append(line("M307,268 C313,261 323,261 329,268 C323,273 313,273 307,268 Z", P["gold"], 1.6))
    items.append(shape(gorget, P["steel"], shades=[("M270,200 L292,200 L290,222 L270,222 Z", P["steel_sh"])], ol=2.2))
    items.append(line("M276,205 C290,198 312,198 328,205", P["gold"], 2))
    return part("torso_back" if back else "torso", *items)


def abdomen() -> str:
    waist = "M276,334 L324,334 C328,356 332,376 334,396 L264,398 C266,376 270,356 276,334 Z"
    belt = "M261,386 C288,380 314,380 339,386 L339,404 C314,398 288,398 261,404 Z"
    return part("abdomen",
                shape(waist, P["coat"], shades=[("M262,330 L286,330 C282,356 284,380 290,400 L262,400 Z", P["coat_sh"])],
                      lines=["M310,338 L314,392"], line_color=P["gold"], line_w=1.6),
                shape(belt, P["leather"], shades=[("M258,394 L342,392 L342,408 L258,408 Z", P["leather_sh"])]),
                shape("M302,382 L318,381 L319,399 L303,400 Z", P["gold"], shades=[("M310,380 L320,380 L320,400 L311,400 Z", P["gold_sh"])], ol=2),
                fill("M307,387 L314,386 L314,394 L307,395 Z", P["leather_sh"]))


def tabard() -> str:
    d = "M296,398 L322,398 L327,520 L319,550 L312,532 L304,552 L294,520 Z"
    return part("tabard", shape(d, P["cloth"], shades=[("M292,396 L304,396 L302,556 L292,556 Z", P["cloth_sh"])]),
                shape("M311,440 C306,448 308,456 311,459 C314,456 316,448 311,440 Z", P["coat"], ol=0),
                line("M300,462 C306,455 316,455 322,462 C316,467 306,467 300,462 Z", P["coat"], 1.6),
                line("M298,412 L324,412", P["coat"], 2.4), line("M300,504 L325,504", P["coat"], 2.4))


def coat_back() -> str:
    d = ("M262,394 L338,394 C350,460 362,560 372,650 L352,640 L340,662 L322,644 L300,668 L280,646 "
         "L258,664 L240,644 L226,652 C236,560 250,460 262,394 Z")
    return part("coat_back", shape(d, P["coat_in"], shades=[("M300,394 L380,394 L380,670 L300,670 Z", P["coat_sh"])],
                                   lines=["M300,400 L300,660"], line_color=P["coat_sh"]),
                line("M228,646 L240,638 L258,658 L280,640 L300,662 L322,638 L340,656 L352,634 L370,644", P["gold_sh"], 2))


def coat_flap_near() -> str:
    d = "M262,396 L294,398 C290,470 290,560 296,632 L278,626 L264,646 L250,628 L232,636 C238,560 248,470 262,396 Z"
    return part("coat_near", shape(d, P["coat"], shades=[
        ("M226,396 L258,396 C250,480 246,560 246,640 L226,640 Z", P["coat_sh"]),
        ("M280,420 C282,500 284,570 288,628 L294,628 C290,560 290,480 292,420 Z", P["coat_hi"]),
    ]), line("M234,634 L250,626 L264,644 L278,624 L295,630", P["gold"], 2.4))


def coat_flap_far() -> str:
    d = "M322,398 L338,396 C348,470 356,560 364,626 L352,620 L342,640 C338,560 330,470 322,398 Z"
    return part("coat_far", shape(d, P["coat_sh"]), line("M343,638 L352,620 L363,625", P["gold_sh"], 2))


def cape(back: bool = False) -> str:
    d = ("M252,212 C280,202 324,202 350,212 C372,300 384,420 392,560 L382,600 L370,578 L362,640 L348,610 "
         "L322,656 L300,620 L276,654 L250,612 L232,640 L224,584 L212,604 L206,560 C214,420 228,300 252,212 Z")
    if not back:
        return part("cape", shape(d, P["coat_in"], shades=[
            ("M200,200 L246,210 C236,320 226,440 220,600 L200,600 Z", P["cape"]),
            ("M356,210 L400,200 L400,600 L384,600 C380,440 370,320 356,210 Z", P["cape_sh"]),
        ]))
    return part("cape_back", shape(d, P["cape"], shades=[
        ("M300,200 L400,200 L400,660 L300,660 C330,500 330,340 300,200 Z", P["cape_sh"]),
        ("M240,240 C236,330 232,430 228,540 L236,540 C240,430 244,330 248,240 Z", P["cape_hi"]),
    ], lines=["M262,260 C258,380 252,480 246,600", "M338,260 C344,380 350,480 356,600"], line_color=P["cape_sh"], line_w=2),
        line("M254,214 C280,205 322,205 348,214", P["gold"], 3),
        shape("M300,300 C292,314 296,328 300,332 C304,328 308,314 300,300 Z", P["gold_sh"], ol=0),
        line("M280,336 C292,324 308,324 320,336 C308,346 292,346 280,336 Z", P["gold_sh"], 2.2),
        line("M300,340 L300,372", P["gold_sh"], 1.6),
        fill("M270,520 C276,516 282,522 278,530 C272,534 266,528 270,520 Z", P["cape_sh"]),
        fill("M328,560 C334,556 340,562 336,570 C330,574 324,568 328,560 Z", P["cape_sh"]))


# ---------------------------------------------------------------------------------------------- limbs

def legs() -> list[str]:
    out = []
    for side, dx, sh in (("n", 0, False), ("f", 1, True)):
        if side == "n":
            thigh = "M262,410 C282,404 300,408 304,418 C302,480 296,540 292,596 L260,596 C258,540 258,470 262,410 Z"
            boot = ("M258,586 L294,586 C296,640 294,700 296,738 C306,746 320,754 322,768 L256,770 "
                    "C258,740 256,690 258,640 Z")
            cop = "M257,578 C268,566 288,566 299,579 C297,600 290,612 278,616 C266,612 259,600 257,578 Z"
            trim = "M259,624 C270,628 284,628 295,624"
        else:
            thigh = "M306,412 C322,406 336,410 340,420 C342,480 342,540 342,592 L312,592 C310,540 306,470 306,412 Z"
            boot = ("M312,582 L342,582 C344,640 342,700 344,736 C352,742 362,750 364,762 L312,764 "
                    "C312,700 310,640 312,582 Z")
            cop = "M311,575 C320,565 336,565 345,576 C343,596 337,606 328,610 C318,606 312,596 311,575 Z"
            trim = "M313,620 C322,623 334,623 343,620"
        base_p = P["pants_sh"] if sh else P["pants"]
        out.append(part(f"thigh_{side}", shape(thigh, base_p, shades=[
            ("M250,400 L276,404 C272,480 270,540 270,600 L250,600 Z" if side == "n" else
             "M300,400 L318,404 C316,480 318,540 320,600 L300,600 Z", P["pants_sh"] if not sh else "#0d0a10")])))
        out.append(part(f"shin_{side}",
                        shape(boot, P["boot"], shades=[
                            ("M250,580 L270,580 C268,660 268,720 266,772 L250,772 Z" if side == "n" else
                             "M306,580 L322,580 C320,660 320,720 320,772 L306,772 Z", "#100d13"),
                            ("M286,640 C288,690 288,720 290,738 L294,738 C292,710 292,680 292,640 Z" if side == "n" else
                             "M336,640 C338,690 338,716 340,734 L342,734 C342,700 342,670 342,640 Z", P["boot_hi"]),
                        ]),
                        line(trim, P["gold"], 2.2),
                        shape(cop, P["steel"], shades=[("M250,570 L276,570 L272,620 L250,620 Z" if side == "n" else
                                                        "M306,570 L326,570 L322,616 L306,616 Z", P["steel_sh"])],
                              lines=["M268,580 C276,574 286,574 292,582" if side == "n" else "M320,578 C326,572 334,572 340,580"],
                              line_color=P["steel_hi"], line_w=1.4)))
    return out


def arms() -> list[str]:
    out = []
    # near (weapon) arm, screen left
    out.append(part("arm_n",
                    shape("M254,224 C266,214 284,218 288,232 C286,262 280,292 277,320 L249,318 C247,290 249,256 254,224 Z",
                          P["coat"], shades=[("M240,220 L262,220 C258,262 256,292 258,322 L240,322 Z", P["coat_sh"])]),
                    shape("M242,228 C248,206 278,200 293,214 C295,226 291,238 285,246 C270,240 254,240 243,245 Z",
                          P["steel"], shades=[("M236,200 L262,200 C256,220 252,232 250,250 L236,250 Z", P["steel_sh"]),
                                             ("M272,208 C282,212 288,218 290,226 L286,228 C282,220 278,216 270,212 Z", P["steel_hi"])]),
                    shape("M243,245 C256,240 272,242 285,247 L283,261 C270,255 256,255 245,259 Z", P["steel"],
                          shades=[("M240,240 L258,240 L258,262 L240,262 Z", P["steel_sh"])], ol=2.2),
                    line("M244,244 C256,239 272,241 285,246", P["gold"], 2.2)))
    out.append(part("fore_n",
                    shape("M249,314 L277,316 C279,346 281,376 281,400 L255,402 C253,376 251,346 249,314 Z", P["coat"],
                          shades=[("M240,310 L260,310 L262,404 L240,404 Z", P["coat_sh"])]),
                    shape("M251,344 L280,344 L281,397 L255,399 Z", P["steel"],
                          shades=[("M245,340 L262,340 L264,402 L245,402 Z", P["steel_sh"])],
                          lines=["M253,358 L280,357", "M254,384 L281,383"], line_color=P["gold"], line_w=1.8)))
    out.append(part("hand_n",
                    shape("M255,397 L283,397 C287,406 287,418 281,426 C273,431 262,429 258,421 C253,412 253,404 255,397 Z",
                          P["leather"], shades=[("M250,396 L264,396 L264,432 L250,432 Z", P["leather_sh"])],
                          lines=["M262,412 L280,411", "M262,419 L279,419"], line_w=1.2)))
    # far arm, screen right, mostly behind the torso
    out.append(part("arm_f",
                    shape("M326,222 C338,214 350,218 352,230 C354,260 352,290 350,316 L332,316 C330,290 328,256 326,222 Z",
                          P["coat_sh"]),
                    shape("M326,216 C334,206 350,206 357,220 L355,237 C345,232 334,232 326,236 Z", P["steel"],
                          shades=[("M320,200 L336,200 L334,240 L320,240 Z", P["steel_sh"])], ol=2.2)))
    out.append(part("fore_f",
                    shape("M332,312 L352,312 C354,340 356,370 356,394 L338,396 C336,370 334,340 332,312 Z", P["coat_sh"]),
                    shape("M334,346 L354,346 L356,392 L338,393 Z", P["steel_sh"], lines=["M335,360 L355,359"],
                          line_color=P["gold_sh"], line_w=1.6)))
    out.append(part("hand_f",
                    shape("M336,391 L357,391 C361,402 359,414 351,420 C343,421 337,413 336,391 Z", P["leather_sh"])))
    return out


def lantern() -> str:
    return part("lantern",
                line("M334,400 L334,418", OL, 2.2),
                shape("M325,418 L343,418 L346,425 L322,425 Z", P["gold"], ol=2),
                '<rect x="324" y="425" width="20" height="25" rx="3" fill="url(#soulglow)" stroke="#1a1016" stroke-width="2"/>',
                line("M331,425 L331,450", P["gold_sh"], 1.6), line("M337,425 L337,450", P["gold_sh"], 1.6),
                shape("M322,450 L346,450 L342,457 L326,457 Z", P["gold"], ol=2))


# ---------------------------------------------------------------------------------------------- weapon
# Drawn horizontally around pivot (WX, WY) = the grip centre; +x points to the blade.
WX, WY = 300, 700


def weapon_parts() -> list[str]:
    x, y = WX, WY
    grip = part("w_grip",
                shape(f"M{x-28},{y-6} L{x+26},{y-6} L{x+26},{y+6} L{x-28},{y+6} Z", P["leather"],
                      lines=[f"M{x-20+i*8},{y-6} L{x-14+i*8},{y+6}" for i in range(6)], line_color=P["leather_sh"], line_w=1.6),
                shape(f"M{x-38},{y} C{x-38},{y-9} {x-28},{y-10} {x-28},{y} C{x-28},{y+10} {x-38},{y+9} {x-38},{y} Z", P["gold"], ol=2),
                shape(f"M{x+24},{y-11} L{x+42},{y-11} L{x+42},{y+11} L{x+24},{y+11} Z", P["steel"],
                      shades=[(f"M{x+24},{y+2} L{x+42},{y+2} L{x+42},{y+12} L{x+24},{y+12} Z", P["steel_sh"])], ol=2.2),
                f'<circle cx="{x+33}" cy="{y}" r="3.2" fill="{P["gold"]}" stroke="{OL}" stroke-width="1.4"/>')
    blade = part("w_blade",
                 shape(f"M{x+38},{y-10} L{x+250},{y-13} L{x+274},{y-4} C{x+268},{y+5} {x+250},{y+11} {x+228},{y+13} L{x+38},{y+10} Z",
                       "#4b4d5c", shades=[(f"M{x+38},{y+4} L{x+280},{y-2} L{x+280},{y+16} L{x+38},{y+16} Z", "#d8dbe6"),
                                          (f"M{x+38},{y-14} L{x+280},{y-14} L{x+280},{y-8} L{x+38},{y-6} Z", "#2c2d37")],
                       lines=[f"M{x+60},{y-2} L{x+200},{y-4}"], line_color=P["gold"], line_w=2),
                 f'<circle cx="{x+70}" cy="{y-2}" r="2.6" fill="{P["soul"]}"/>')
    shaft = part("w_shaft",
                 shape(f"M{x-238},{y-5} L{x-30},{y-5} L{x-30},{y+5} L{x-238},{y+5} Z", "#2e2630",
                       shades=[(f"M{x-240},{y+1} L{x-28},{y+1} L{x-28},{y+6} L{x-240},{y+6} Z", "#1b151d")],
                       lines=[f"M{x-120},{y-5} L{x-120},{y+5}", f"M{x-200},{y-5} L{x-200},{y+5}"], line_color=P["gold"], line_w=3),
                 shape(f"M{x-250},{y} L{x-238},{y-7} L{x-238},{y+7} Z", P["gold"], ol=2))
    return [shaft, grip, blade]


# ---------------------------------------------------------------------------------------------- files

def front_svg() -> str:
    a = arms()
    return svg(cape(), hair_back(), coat_back(), *legs(), coat_flap_far(), *a[3:], lantern(), torso(), abdomen(),
               tabard(), coat_flap_near(), *a[:3], head_front(), *weapon_parts(), extra_defs=SOUL_DEFS)


def back_svg() -> str:
    return svg(torso(back=True), head_back(), cape(back=True), extra_defs=SOUL_DEFS)


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    for name, text in (("seris_front.svg", front_svg()), ("seris_back.svg", back_svg()),
                       ("seris_portrait.svg", portrait_svg())):
        with open(os.path.join(OUT, name), "w", encoding="utf-8") as f:
            f.write(text)
        print("wrote", name)


if __name__ == "__main__":
    main()
