#!/usr/bin/env python3
"""Writes what mend_poses.gd found into the pose tables. Only the numbers it changed; a key it added gets a line of its own.

    python3 apply_poses.py game [--who=wolf] /tmp/mended.0.json [/tmp/mended.1.json ...]

A move that both bodies know (curse_poses.gd) stands there twice, the man's first: say --who=wolf for the second.
"""
import json, re, sys

FILES = ["src/vale/heroes/hero_reeve.gd", "src/vale/heroes/wolf_reeve.gd", "src/vale/arts/art_poses.gd", "src/vale/arts/hunter_poses.gd", "src/vale/arts/wolf_poses.gd", "src/vale/arts/curse_poses.gd", "src/vale/arts/ultimate_poses.gd", "src/vale/defence/guard_poses.gd"]


def written(value):
    def short(x):
        x = round(x, 2) + 0.0
        return ("%.2f" % x).rstrip("0").rstrip(".") if x != int(x) else "%d" % x
    if isinstance(value, list):
        return "Vector3(%s)" % ", ".join(short(x) for x in value)
    text = short(value)
    return text if "." in text else text + ".0"


def table(lines, name, wolf=False):
    """First and last line of the keys of a move."""
    head = re.compile(r'^(const %s: Array = \[|\t&"%s": \[)\s*$' % (name, name))
    after = next((i for i, line in enumerate(lines) if line.startswith("const WOLF: Dictionary")), 0) if wolf else 0
    for i, line in enumerate(lines):
        if i >= after and head.match(line):
            end = i + 1
            while not re.search(r"\}\]", lines[end]):
                end += 1
            return i + 1, end
    return None


def at(line):
    found = re.match(r'^\s*\{"t": ([\d.]+)', line)
    return float(found.group(1)) if found else None


def main():
    game, plans, wolf = sys.argv[1], {}, "--who=wolf" in sys.argv
    for path in [a for a in sys.argv[2:] if not a.startswith("--")]:
        plans.update({k: v for k, v in json.load(open(path)).items() if v})
    for path in FILES:
        lines = open(f"{game}/{path}").read().split("\n")
        touched = 0
        for plan in plans.values():
            where = table(lines, plan["in"], wolf)
            if where is None:
                continue
            for key in sorted(plan["keys"], key=lambda k: k["t"]):
                first, last = table(lines, plan["in"], wolf)
                rows = [i for i in range(first, last + 1) if at(lines[i]) is not None]
                if key["new"]:
                    body = ", ".join(f'"{c}": {written(v)}' for c, v in key["set"].items())
                    before = next(i for i in rows if at(lines[i]) > key["t"])
                    tabs = re.match(r"^\s*", lines[before]).group(0)
                    lines.insert(before, f'{tabs}{{"t": {key["t"]:g}, {body}}},')
                else:
                    row = next(i for i in rows if abs(at(lines[i]) - key["t"]) < 0.01)
                    for channel, value in key["set"].items():
                        old = re.compile(r'"%s": (Vector3\([^)]*\)|[-\d.]+)' % channel)
                        new = f'"{channel}": {written(value)}'
                        if old.search(lines[row]):
                            lines[row] = old.sub(new, lines[row], count=1)
                        else:
                            lines[row] = re.sub(r"\}", f", {new}}}", lines[row], count=1)
                touched += 1
        if touched:
            open(f"{game}/{path}", "w").write("\n".join(lines))
            print(path, touched, "keys")


main()
