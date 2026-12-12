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


def run(cmd: list[str]) -> tuple[str, int]:
    res = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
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

    out, code = run([a.godot, "--headless", "--path", GAME, "-s", "res://tests/run_tests.gd"])
    print(out.strip().splitlines()[-1] if out.strip() else out)
    ok &= code == 0

    hashes = []
    for _ in range(2):
        out, _ = run([a.godot, "--headless", "--path", GAME, "--fixed-fps", "60", "--",
                      f"--replay={REPLAY}", "--quit-at=480"])
        hashes.append(state_hash(out))
    same = hashes[0] != "" and hashes[0] == hashes[1]
    print(f"replay determinism (headless x2): {'OK' if same else 'FAILED'} {hashes}")
    ok &= same

    if a.render:
        dirs = [tempfile.mkdtemp(), tempfile.mkdtemp()]
        prefix = ["xvfb-run", "-a", "-s", "-screen 0 1280x720x24"] if sys.platform.startswith("linux") and not os.environ.get("DISPLAY") else []
        extra = ["--rendering-method", "gl_compatibility"] if prefix else []
        for d in dirs:
            run(prefix + [a.godot, "--path", GAME, *extra, "--fixed-fps", "60", "--resolution", "1280x720", "--",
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
