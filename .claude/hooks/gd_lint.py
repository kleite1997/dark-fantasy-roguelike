"""PostToolUse: format and lint GDScript after edits. Silently skips if gdtoolkit is not installed."""
import shutil
import subprocess
import sys

from _common import project_dir, read_input, rel_path


def main() -> None:
    data = read_input()
    path = (data.get("tool_input") or {}).get("file_path", "")
    if not path.endswith(".gd"):
        sys.exit(0)
    target = str(project_dir(data) / rel_path(data, path))
    if shutil.which("gdformat"):
        subprocess.run(["gdformat", target], capture_output=True, text=True)
    if shutil.which("gdlint"):
        res = subprocess.run(["gdlint", target], capture_output=True, text=True)
        if res.returncode != 0:
            print(f"gdlint found problems in {path}:\n{res.stdout}{res.stderr}", file=sys.stderr)
            sys.exit(2)
    sys.exit(0)


if __name__ == "__main__":
    main()
