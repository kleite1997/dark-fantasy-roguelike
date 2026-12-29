"""Stop hook: once per session, if many files are not committed, ask for a commit and /session-handoff."""
import subprocess
import sys

from _common import project_dir, read_input

THRESHOLD = 5


def main() -> None:
    data = read_input()
    if data.get("stop_hook_active"):
        sys.exit(0)
    root = project_dir(data)
    marker = root / ".git" / f"handoff-reminded-{data.get('session_id', 'unknown')}"
    if marker.exists():
        sys.exit(0)
    try:
        out = subprocess.run(["git", "status", "--porcelain"], cwd=root, capture_output=True, text=True, timeout=10).stdout
    except (OSError, subprocess.SubprocessError):
        sys.exit(0)
    changed = [line[3:] for line in out.splitlines() if line.strip()]
    if len(changed) >= THRESHOLD:
        try:
            marker.touch()
        except OSError:
            pass
        print(f"{len(changed)} files are not committed. Commit and push them; if this work session is ending, "
              "run /session-handoff.", file=sys.stderr)
        sys.exit(2)
    sys.exit(0)


if __name__ == "__main__":
    main()
