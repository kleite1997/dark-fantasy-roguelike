"""Generates the scripted PoC smoke replay: action moves, attack, dodge, camera turn, tactical move order.
Usage: python tools/replay/make_poc_replay.py game/tests/fixtures/poc_smoke.replay.json
Camera starts at yaw 45 degrees: "back" moves toward +x/+z (into the arena), "left" toward -x/+z.
"""
import json
import sys


def main(out: str) -> None:
    frames: dict[str, dict] = {}

    def at(f: int, move=(0.0, 0.0), pressed=(), cmds=()) -> None:
        frames[str(f)] = {"move": list(move), "pressed": list(pressed), "cmds": list(cmds)}

    for f in range(21, 51):
        at(f, move=(0.0, -1.0))          # walk into the arena
    at(51, pressed=["attack"])
    for f in range(70, 90):
        at(f, move=(1.0, 0.0))           # strafe right
    at(90, move=(1.0, 0.0), pressed=["dodge"])
    at(120, pressed=["cam_right"])
    for f in range(130, 150):
        at(f, move=(0.0, -1.0))
    at(170, pressed=["toggle_tactical"])
    at(180, cmds=[{"type": "move_order", "cell": [8, 2]}])
    at(190, pressed=["toggle_tactical"])
    at(330, pressed=["toggle_tactical"])
    at(335, cmds=[{"type": "move_order", "cell": [6, 2]}])
    at(340, pressed=["toggle_tactical"])
    at(400, pressed=["cam_left"])
    at(420, pressed=["attack"])
    at(445, pressed=["attack"])
    data = {"version": 1, "seed": 1337, "frames": frames}
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=1)
    print(f"wrote {out} ({len(frames)} active frames)")


if __name__ == "__main__":
    main(sys.argv[1])
