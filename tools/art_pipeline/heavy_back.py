"""The heavy attack seen from behind (back-right): the front-right poses drawn again with the camera at her back, so timing,
light and physics are heavy_attack.py's own. Pictures: seris_64_src/heavy_back.

    python tools/art_pipeline/heavy_back.py      # writes the clip and the stance into the game's set
"""
import json

import heavy_attack as front
from animate_set import ROOT

# Changes to the front poses: where the fists and the floor are in the new drawings, and what hangs loose there.
SEEN = {
    "q1_stance": dict(base=56, fists=[(57, 27), (27, 34)], hair=[(0, 0, 28, 26)],
                      loose=[(0, 0, 30, 25, 36, 14), (0, 25, 24, 50, 30, 32)]),
    "q2_coil": dict(base=50, fists=[(16, 35), (23, 32)], hair=[(44, 10, 64, 28)],
                    loose=[(44, 10, 64, 28, 40, 14), (46, 28, 68, 44, 42, 32)]),
    "q3_heave": dict(base=58, fists=[(16, 6), (22, 7)], axis=(-.989, -.148), hair=[(18, 22, 42, 40)],
                     loose=[(17, 22, 34, 40, 42, 18), (17, 40, 40, 54, 46, 34)]),
    "p1_windup": dict(base=73, fists=[(15, 18), (20, 23)], axis=(-.627, -.779), hair=[(43, 14, 58, 37)],
                      loose=[(46, 14, 58, 37, 42, 18), (46, 38, 71, 57, 38, 46)]),
    "p2_leap": dict(base=81, fists=[(22, 13), (27, 15)], axis=(-.70, -.714), front=False, hair=[(0, 34, 20, 52)],
                    loose=[(0, 34, 18, 52, 24, 32), (0, 52, 18, 68, 28, 50)]),
    "q4_descend": dict(base=59, fists=[(51, 34), (42, 42)], hair=[(8, 0, 42, 20)],
                       loose=[(8, 0, 38, 20, 34, 26), (0, 14, 14, 45, 20, 36)]),
    "p3_strike": dict(base=51, fists=[(62, 23), (46, 23)], hair=[(7, 6, 32, 23)],
                      loose=[(7, 6, 32, 23, 38, 12), (0, 27, 26, 45, 32, 30)]),
    "p4_impact": dict(base=43, fists=[(60, 40), (51, 38)], axis=(.965, .262), front=False, hair=[(18, 1, 38, 20)],
                      loose=[(18, 1, 36, 22, 42, 12), (0, 21, 26, 37, 32, 30)]),
    "q5_settle": dict(base=44, fists=[(50, 38), (40, 32)], hair=[(20, 14, 34, 32)],
                      loose=[(19, 18, 32, 30, 38, 12), (8, 38, 26, 45, 30, 34)]),
    "q6_wrench": dict(base=66, x=85, fists=[(45, 32), (37, 23)], axis=(.618, .787), hair=[(20, 32, 37, 44)],
                      loose=[(20, 32, 37, 44, 14, 28), (32, 44, 45, 54, 28, 46)]),
    "p5_recover": dict(base=58, fists=[(34, 34), (18, 32)], axis=(.995, .104), hair=[(46, 13, 57, 30)],
                       loose=[(46, 13, 57, 30, 40, 14), (44, 38, 59, 51, 36, 38)]),
}
POSES = {name: {**front.POSES[name], **change, "folder": "heavy_back"} for name, change in SEEN.items()}


def export(sheet: dict) -> None:
    front.export(sheet, "back_right", POSES)


if __name__ == "__main__":
    path = ROOT / "game/assets/characters/seris/pixel/seris_64/sheet.json"
    sheet = json.loads(path.read_text())
    export(sheet)
    path.write_text(json.dumps(sheet, indent=1) + "\n")
