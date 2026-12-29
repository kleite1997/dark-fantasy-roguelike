#!/usr/bin/env python3
"""Writes the keys that game/tests/pose_mend.tscn found into the drawn keys of the moves.

    python tools/vale/mend_keys.py found.json [more.json ...] [--only=cut_fall,skewer] [--skip=last_sin] [--wolf] [--dry]

A key that is at the same tick gets the new values; else a key is put in where it belongs. Nothing else of the file changes, so the
difference can be read, and a move that looks worse on film is taken back with git.
"""
import json
import re
import sys
from pathlib import Path

HEROES = Path(__file__).resolve().parents[2] / "game/src/vale"
FILES = [HEROES / p for p in ("heroes/hero_reeve.gd", "heroes/wolf_reeve.gd", "arts/art_poses.gd", "arts/hunter_poses.gd", "arts/curse_poses.gd",
                              "arts/ultimate_poses.gd", "arts/wolf_poses.gd", "defence/guard_poses.gd")]
# moves whose keys stand in a constant of another name
NAMED = {"cut_down": "REAP", "cut_back": "REAP_BACK", "cut_fall": "FELL", "verdict": "WHIRL", "chain": "THROWN", "skewer": "LIFTED", "drive": "TWISTED",
         "reave_a": "REAVE_A", "reave_b": "REAVE_B", "reave_c": "REAVE_C", "hew": "HEW", "claw_a": "RAKE", "wheel": "REEL"}
TICK = re.compile(r'^(\s*)\{"t": ([\d.]+)')


def block(lines, move, wolf):
    """[first line of its keys, line that ends them]"""
    head = re.compile(r"^const %s: Array = \[" % NAMED[move]) if move in NAMED else re.compile(r'^\s*&?"%s": \[' % re.escape(move))
    for i, line in enumerate(lines):
        if not head.match(line):
            continue
        j = i + 1
        while j < len(lines) and not re.match(r"^\s*\]", lines[j]) and not re.search(r"\}\]", lines[j - 1]):
            j += 1
        other = ('"way"', '"headr"') if wolf else ('"aim"', '"look"')      # the man and the wolf have moves of the same name
        if any(TICK.match(l) for l in lines[i:j]) and not any(word in l for l in lines[i:j] for word in other):
            return i, j
    return None


def said(value):
    if isinstance(value, list):
        return "Vector3(%s)" % ", ".join("%g" % v for v in value)
    return "%g" % value


def put(line, key, value):
    old = re.compile(r'"%s": (Vector3\([^)]*\)|-?[\d.]+)' % key)
    if old.search(line):
        return old.sub('"%s": %s' % (key, said(value)), line, count=1)
    end = line.rindex("}")
    return '%s, "%s": %s%s' % (line[:end], key, said(value), line[end:])


def mend(lines, move, keys, wolf):
    where = block(lines, move, wolf)
    if where is None:
        return False
    for key in keys:
        t = key["t"]
        first, end = block(lines, move, wolf)
        rows = [(i, float(TICK.match(lines[i]).group(2))) for i in range(first, end) if TICK.match(lines[i])]
        if t > rows[-1][1] + 0.3:      # past its last drawn key it is standing again, and no key of this move holds there
            continue
        same = [i for i, at in rows if abs(at - t) <= 0.3]
        if same:
            at = same[0]
        else:
            before = [i for i, was in rows if was < t]
            at = (before[-1] + 1) if before else rows[0][0]
            lines.insert(at, '%s{"t": %g},' % (TICK.match(lines[rows[0][0]]).group(1), t))
        for name, value in key.items():
            if name != "t":
                lines[at] = put(lines[at], name, value)
    return True


def main():
    asked = {a.split("=")[0]: a.split("=")[1].split(",") if "=" in a else [] for a in sys.argv[1:] if a.startswith("--")}
    found = {}
    for name in sys.argv[1:]:
        if not name.startswith("--"):
            found.update(json.loads(Path(name).read_text()))
    texts = {f: f.read_text().split("\n") for f in FILES if f.exists()}
    for move, keys in found.items():
        if not keys or move in asked.get("--skip", []) or ("--only" in asked and move not in asked["--only"]):
            continue
        done = [f.name for f, lines in texts.items() if mend(lines, move, keys, "--wolf" in asked)]
        print("%-28s %d keys  %s" % (move, len(keys), ", ".join(done) or "NOT FOUND"))
        assert len(done) <= 1, "the same move in two files"
    if "--dry" not in asked:
        for f, lines in texts.items():
            if f.read_text() != "\n".join(lines):
                f.write_text("\n".join(lines))


if __name__ == "__main__":
    main()
