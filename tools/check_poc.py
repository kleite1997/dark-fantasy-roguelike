"""M0 checks in one command: unit tests, replay determinism (headless x2), optional screenshot determinism.
Usage: python tools/check_poc.py --godot /path/to/godot [--render]
--render needs a display (Keanu's PC) or xvfb-run on Linux; it compares screenshots of two replay runs byte for byte.
"""
import argparse
import filecmp
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = os.path.join(ROOT, "game")
REPLAY = "res://tests/fixtures/poc_smoke.replay.json"
FRAMES = "10,56,95,125,180,300,426,480"
POC_SCENE = "res://scenes/main.tscn"  # the M0 PoC; the main scene is now the M1 Combat Lab


def run(cmd: list[str]) -> tuple[str, int]:
    res = subprocess.run(cmd, capture_output=True, text=True, timeout=1500)
    return res.stdout + res.stderr, res.returncode


def state_hash(out: str) -> str:
    m = re.search(r"STATE_HASH (\w+)", out)
    return m.group(1) if m else ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--godot", default=shutil.which("godot") or "godot")
    ap.add_argument("--render", action="store_true")
    a = ap.parse_args()
    ok = True

    # A new class file is unknown until the project is imported, and the tests would then wait for ever.
    out, _ = run([a.godot, "--headless", "--path", GAME, "--import"])
    if "Parse Error" in out:
        print("import: " + next(l for l in out.splitlines() if "Parse Error" in l))
        return 1

    for suite in ["res://tests/run_tests.tscn", "res://tests/audit_m1_combat.tscn"]:
        out, code = run([a.godot, "--headless", "--path", GAME, suite])
        # Godot may complain about what it still holds as it closes, after the result: the result is the last line that counts.
        last = next((x for x in reversed(out.splitlines()) if " passed, " in x), "no result")
        print(f"{suite}: {last}")
        if "SCRIPT ERROR" in out:
            print("  a script error stopped something in it")
        if code != 0:
            print(f"  it closed with code {code}")
        ok &= code == 0 and " 0 failed" in last and "SCRIPT ERROR" not in out

    hashes = []
    for _ in range(2):
        out, _ = run([a.godot, "--headless", "--path", GAME, POC_SCENE, "--fixed-fps", "60", "--",
                      f"--replay={REPLAY}", "--quit-at=480"])
        hashes.append(state_hash(out))
    same = hashes[0] != "" and hashes[0] == hashes[1]
    print(f"replay determinism (headless x2): {'OK' if same else 'FAILED'} {hashes}")
    ok &= same

    # M1 Combat Lab: one scripted replay per variant, each run twice; hashes must match and no script errors.
    for m in [*"ABCDE", "pact"]:
        lab_hashes = []
        errors = False
        for _ in range(2):
            out, code = run([a.godot, "--headless", "--path", GAME, "--fixed-fps", "60", "--",
                             f"--replay=res://tests/fixtures/lab_{m}.replay.json", "--quit-at=2400"])
            lab_hashes.append(state_hash(out))
            errors |= "SCRIPT ERROR" in out or code != 0
        same = lab_hashes[0] != "" and lab_hashes[0] == lab_hashes[1] and not errors
        print(f"lab variant {m} replay determinism: {'OK' if same else 'FAILED'} {lab_hashes[0]}{' (script errors)' if errors else ''}")
        ok &= same

    # Horde Lab: a recorded bot night, played back twice.
    horde = []
    for _ in range(2):
        out, code = run([a.godot, "--headless", "--path", GAME, "res://scenes/horde_lab.tscn", "--fixed-fps", "60", "--",
                         "--replay=res://tests/fixtures/horde.replay.json", "--quit-at=2400"])
        horde.append("" if "SCRIPT ERROR" in out or code != 0 else state_hash(out))
    same = horde[0] != "" and horde[0] == horde[1]
    print(f"horde lab replay determinism: {'OK' if same else 'FAILED'} {horde[0]}")
    ok &= same

    # The Vale: a bot that dies at the chapel and goes back for what it dropped, played back twice.
    vale = []
    for _ in range(2):
        out, code = run([a.godot, "--headless", "--path", GAME, "res://scenes/vale.tscn", "--fixed-fps", "60", "--",
                         "--replay=res://tests/fixtures/vale.replay.json", "--quit-at=4200"])
        vale.append("" if "SCRIPT ERROR" in out or code != 0 else state_hash(out))
    same = vale[0] != "" and vale[0] == vale[1]
    print(f"vale replay determinism: {'OK' if same else 'FAILED'} {vale[0]}")
    ok &= same

    if a.render:
        dirs = [tempfile.mkdtemp(), tempfile.mkdtemp()]
        prefix = ["xvfb-run", "-a", "-s", "-screen 0 1280x720x24"] if sys.platform.startswith("linux") and not os.environ.get("DISPLAY") else []
        extra = ["--rendering-method", "gl_compatibility"] if prefix else []
        for d in dirs:
            run(prefix + [a.godot, "--path", GAME, POC_SCENE, *extra, "--fixed-fps", "60", "--resolution", "1280x720", "--",
                          f"--replay={REPLAY}", f"--capture-frames={FRAMES}", f"--out={d}", "--quit-at=480"])
        names = sorted(os.listdir(dirs[0]))
        diff = [n for n in names if not filecmp.cmp(os.path.join(dirs[0], n), os.path.join(dirs[1], n), shallow=False)]
        print(f"screenshot determinism: {len(names)} frames, {'OK' if names and not diff else 'DIFFERENT: ' + str(diff)}")
        print(f"screenshots: {dirs[0]}")
        ok &= bool(names) and not diff

    print("ALL CHECKS PASSED" if ok else "CHECKS FAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
