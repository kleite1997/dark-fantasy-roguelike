"""Stop hook: once per session, if many files changed but STATE.md did not, ask for /session-handoff."""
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
    if len(changed) >= THRESHOLD and "STATE.md" not in changed:
        try:
            marker.touch()
        except OSError:
            pass
        print(f"{len(changed)} files changed but STATE.md was not updated. Run /session-handoff before stopping "
              "if this work session is ending; otherwise continue.", file=sys.stderr)
        sys.exit(2)
    sys.exit(0)


if __name__ == "__main__":
    main()
