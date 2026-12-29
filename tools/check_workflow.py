"""The rules of CLAUDE.md that a script can check, for cloud threads, where the hooks do not run.
Usage: python tools/check_workflow.py          before pushing; exit code 1 if something is broken
       python tools/check_workflow.py --next   next free ADR and known-issue numbers over all branches
Standard library only. It reads; it changes nothing except `git fetch`.
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAX_CLAUDE_LINES = 120
MAX_DESCRIPTION = 1024  # longer skill descriptions are cut
OLD_TWINS = {"0008"}  # two ADRs share this number since M0; ADRs are never renamed


def git(*args: str) -> str:
    res = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace")
    return res.stdout if res.returncode == 0 else ""


def branches() -> list[str]:
    return [b for b in git("for-each-ref", "refs/remotes/origin", "--format=%(refname)").split() if not b.endswith("/HEAD")]


def adr_files(ref: str) -> set[str]:
    return {Path(p).name for p in git("ls-tree", "--name-only", ref, "docs/decisions/").splitlines() if re.match(r"\d{4}-", Path(p).name)}


def next_numbers() -> None:
    if subprocess.run(["git", "fetch", "-q", "origin"], cwd=ROOT).returncode:
        print("warning: fetch failed, the numbers may be old")
    adrs, issues = set(), set()
    for ref in [*branches(), "HEAD"]:
        adrs |= {int(n[:4]) for n in adr_files(ref)}
        issues |= {int(n) for f in ("KNOWN_ISSUES.md", "STATE.md") for n in re.findall(r"KI-(\d{3})", git("show", f"{ref}:{f}"))}
    print(f"next ADR {max(adrs, default=0) + 1:04d}, next known issue KI-{max(issues, default=0) + 1:03d}")
    print("Push soon: a number is only yours once it is on GitHub.")


def check() -> int:
    bad: list[str] = []
    note: list[str] = []

    lines = len((ROOT / "CLAUDE.md").read_text(encoding="utf-8").splitlines())
    if lines > MAX_CLAUDE_LINES:
        bad.append(f"CLAUDE.md has {lines} lines, at most {MAX_CLAUDE_LINES}: move detail to a skill or to docs/INDEX.md")

    for skill in sorted((ROOT / ".claude/skills").glob("*/SKILL.md")):
        head = re.match(r"---\n(.*?)\n---", skill.read_text(encoding="utf-8"), re.S)
        text = re.search(r"^description:\s*(.*?)(?=^[\w-]+:|\Z)", head[1] + "\n", re.S | re.M) if head else None
        if not text:
            bad.append(f"{skill.parent.name}: no description, so nobody will find it")
        elif len(" ".join(text[1].split())) > MAX_DESCRIPTION:
            bad.append(f"{skill.parent.name}: description over {MAX_DESCRIPTION} characters")

    # ADRs: accepted ones stay as they are, and a number is used once over all branches.
    for line in git("diff", "--name-status", "origin/main...HEAD", "--", "docs/decisions/").splitlines():
        if not line.startswith("A"):
            bad.append(f"ADRs are append-only, write a new one: {line}")
    here = adr_files("HEAD")
    numbers: dict[str, set[str]] = {}
    for ref in [*branches(), "HEAD"]:
        for name in adr_files(ref):
            numbers.setdefault(name[:4], set()).add(name)
    for number, names in sorted(numbers.items()):
        if len(names) > 1 and names & here and number not in OLD_TWINS:
            bad.append(f"ADR {number} is used twice: {', '.join(sorted(names))}")

    # Paths named in the files every session reads must exist here or on some branch.
    known = set(git("ls-files", "-co", "--exclude-standard").splitlines())
    for ref in branches():
        known |= set(git("ls-tree", "-r", "--name-only", ref).splitlines())
    for name in ("CLAUDE.md", "docs/INDEX.md", "docs/APPROVED.md"):
        path = ROOT / name
        for ref in re.findall(r"`((?:docs|tools|audits|\.claude|game)/[\w./-]+)`", path.read_text(encoding="utf-8") if path.exists() else ""):
            if ref not in known and not any(k.startswith(ref.rstrip("/") + "/") for k in known):
                bad.append(f"{name} names {ref}, which is on no branch")

    # Work that only exists on this machine, and tests that lost something in it.
    branch = git("rev-parse", "--abbrev-ref", "HEAD").strip()
    pushed = f"origin/{branch}" if git("rev-parse", "--verify", "-q", f"refs/remotes/origin/{branch}") else "origin/main"
    waiting = len(git("rev-list", f"{pushed}..HEAD").split())
    dirty = len(git("status", "--porcelain").splitlines())
    if waiting or dirty:
        note.append(f"not on GitHub yet: {waiting} commits, {dirty} changed files")
    diff = git("diff", pushed, "--", "game/tests/*_test.gd", "game/tests/run_tests.gd")
    lost, new = (len(re.findall(rf"^\{sign}(?!\{sign}\{sign}).*(?:_check|check\.call)\(", diff, re.M)) for sign in "-+")
    if lost > new:
        note.append(f"tests lost {lost - new} checks since the last push: say why in the commit")

    for line in note:
        print("note: " + line)
    for line in bad:
        print("BROKEN: " + line)
    print("WORKFLOW CHECK FAILED" if bad else "workflow check passed")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(next_numbers() if "--next" in sys.argv else check())
