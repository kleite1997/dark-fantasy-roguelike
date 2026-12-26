"""Scripted smoke replays (2400 frames: wave 2 arrives at 30 s of game time) for the M1 Combat Lab, one per variant (A-E) and one for the Pact. They exercise each mode's time rules
and order paths so tests and screenshots cover every variant. Not a balance test: inputs are blind.
Usage: python tools/replay/make_lab_replays.py   -> game/tests/fixtures/lab_<mode>.replay.json"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game", "tests", "fixtures")
EAST = [0.707, -0.707]  # camera yaw 45: screen-right-down = world +x
STRIKER, GUARDIAN, CASTER, ELITE = 0, 1, 2, 6


def frame(frames, f):
    return frames.setdefault(str(f), {"move": [0.0, 0.0], "pressed": [], "held": [], "cmds": []})


def press(frames, f, *actions):
    frame(frames, f)["pressed"].extend(actions)


def hold(frames, f0, f1, action):
    for f in range(f0, f1):
        frame(frames, f)["held"].append(action)


def move(frames, f0, f1, v):
    for f in range(f0, f1):
        frame(frames, f)["move"] = v


def cmd(frames, f, c):
    frame(frames, f)["cmds"].append(c)


def order(unit, kind, cell=None, target=None, queue=False):
    o = {"type": "order", "unit": unit, "kind": kind, "queue": queue}
    if cell is not None:
        o["cell"] = cell
    if target is not None:
        o["target"] = target
    return o


def brawl(fr, f0, f1):
    move(fr, f0, f0 + 50, EAST)
    for f in range(f0 + 50, f1, 18):
        press(fr, f, "attack")
    for f in range(f0 + 61, f1, 90):
        press(fr, f, "heavy")
    for f in range(f0 + 140, f1, 150):
        press(fr, f, "dodge")


def build(mode):
    fr = {}
    press(fr, 2, "mode_" + mode.lower())
    if mode == "A":
        brawl(fr, 3, 2300)
        press(fr, 120, "toggle_tactical")
        cmd(fr, 124, order(GUARDIAN, "move", [4, 6]))
        cmd(fr, 126, {"type": "aim", "cell": [7, 5]})
        press(fr, 128, "swap_3")
        press(fr, 130, "special")
        cmd(fr, 132, order(CASTER, "attack", target=ELITE, queue=True))
        press(fr, 150, "toggle_tactical")
        press(fr, 400, "resonate")
    elif mode == "B":
        brawl(fr, 3, 2300)
        hold(fr, 120, 200, "dilate")
        hold(fr, 900, 1300, "dilate")  # runs Focus dry
        cmd(fr, 130, order(GUARDIAN, "attack", target=ELITE))
        cmd(fr, 140, {"type": "aim", "cell": [7, 5]})
        press(fr, 150, "swap_3")
        press(fr, 152, "special")
        press(fr, 400, "resonate")
    elif mode == "C":
        cmd(fr, 5, order(GUARDIAN, "move", [4, 6]))
        cmd(fr, 6, order(CASTER, "move", [2, 3]))
        cmd(fr, 7, {"type": "aim", "cell": [7, 5]})
        press(fr, 8, "swap_3")
        press(fr, 9, "special")
        press(fr, 10, "resonate")
        press(fr, 12, "toggle_tactical")
        brawl(fr, 13, 610)
        cmd(fr, 640, order(GUARDIAN, "attack", target=ELITE))
        press(fr, 650, "toggle_tactical")
        brawl(fr, 651, 1250)
        for k, f in enumerate(range(1280, 2300, 640)):
            cmd(fr, f, order(CASTER, "attack", target=ELITE))
            press(fr, f + 4, "resonate")
            press(fr, f + 8, "toggle_tactical")
            brawl(fr, f + 9, f + 620)
    elif mode == "D":
        brawl(fr, 3, 2300)
        hold(fr, 120, 180, "toggle_tactical")
        cmd(fr, 125, order(GUARDIAN, "move", [4, 5]))
        press(fr, 130, "stance_next")
        cmd(fr, 135, order(CASTER, "attack", target=ELITE))
    elif mode == "E":
        press(fr, 20, "special")
        press(fr, 30, "swap_2")
        move(fr, 40, 110, EAST)
        press(fr, 120, "swap_3")
        press(fr, 125, "special")
        press(fr, 160, "swap_1")
        brawl(fr, 161, 2300)
        press(fr, 420, "toggle_tactical")
    elif mode == "pact":  # variant D, the striker's dark form: turn, cut, slam, dodge, rite; later until it runs dry
        fr.clear()
        press(fr, 2, "mode_d")
        move(fr, 3, 95, EAST)
        press(fr, 60, "pact")
        for f in (130, 160, 190, 262, 292):
            press(fr, f, "attack")
        press(fr, 222, "heavy")
        press(fr, 325, "dodge")
        press(fr, 350, "attack")
        press(fr, 385, "special")
        brawl(fr, 520, 1650)
        press(fr, 1700, "pact")
        brawl(fr, 1770, 2300)
    return {"version": 2, "seed": 1337, "build": "scripted", "frames": fr}


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for m in [*"ABCDE", "pact"]:
        path = os.path.join(OUT, f"lab_{m}.replay.json")
        with open(path, "w") as f:
            json.dump(build(m), f, indent=1)
        print(path)
