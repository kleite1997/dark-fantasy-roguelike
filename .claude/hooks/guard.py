"""PreToolUse guard: enforces rules that must never depend on the model remembering them."""
import re
import sys

from _common import block, project_dir, read_input, rel_path

AUDITOR_SCOPES = {
    "red-team": ("audits/",),
    "qa-engineer": ("audits/", "tests/", "game/tests/"),
}


def check_bash(cmd: str) -> None:
    c = " ".join(cmd.split())
    if re.search(r"git push\b.*(--force\b|--force-with-lease\b|\s-f\b)", c):
        block("Blocked: force-push is not allowed. Open a PR instead.")
    if re.search(r"git push\b.*\b(origin\s+)?(main|master)\b", c):
        block("Blocked: never push directly to main. Push a branch and open a PR.")
    if "--no-verify" in c:
        block("Blocked: --no-verify skips safety checks.")
    if re.search(r"\brm\b.*-\w*r\w*.*docs/decisions", c):
        block("Blocked: ADRs in docs/decisions/ are append-only. Supersede them with a new ADR.")
    if re.search(r"--dangerously-skip-permissions", c):
        block("Blocked: never bypass permissions.")


def check_write(data: dict, tool: str, path: str) -> None:
    rp = rel_path(data, path)
    agent = data.get("agent_type") or ""
    scopes = AUDITOR_SCOPES.get(agent)
    if scopes and not rp.startswith(scopes):
        block(f"Blocked: {agent} may only write in {', '.join(scopes)} (tried {rp}). Auditors never fix the work they audit.")
    if rp.startswith("docs/decisions/") and rp != "docs/decisions/README.md":
        exists = (project_dir(data) / rp).exists()
        if tool == "Edit" or exists:
            block(f"Blocked: {rp} is an accepted ADR (append-only). Write a new ADR that supersedes it.")


def main() -> None:
    data = read_input()
    tool = data.get("tool_name", "")
    tin = data.get("tool_input") or {}
    if tool == "Bash":
        check_bash(tin.get("command", ""))
    elif tool in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
        path = tin.get("file_path") or tin.get("notebook_path") or ""
        if path:
            check_write(data, tool, path)
    sys.exit(0)


if __name__ == "__main__":
    main()
