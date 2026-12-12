# Project constitution

2D dark fantasy roguelike with a gacha system earned only through play. Engine: Godot 4.7.x, typed GDScript.
Read `STATE.md` at the start of every session. Update it (via `/session-handoff`) before ending one.

## Non-negotiables
- All player-facing text, UI, item names, lore and dialogue are in **English**.
- Original IP only. Study references for principles; never copy characters, story, maps, UI or assets.
- No real-money mechanics. Odds are always visible to the player; pity exists for every rare pool.
- Nothing is "done" because it was written. Done = passes its acceptance criteria and was audited by a
  different agent than the one that made it (see Workflow).
- Never fabricate test results, audits, scores or tool capabilities. If something was not run, say so.
- Ask before: installing anything, adding MCP servers, changing permissions, pushing to `main`, deleting files
  outside `prototypes/`, or anything that costs money.

## Workflow (every meaningful task)
RESEARCH -> PLAN -> IMPLEMENT -> TEST -> AUDIT -> FIX -> RETEST -> DOCUMENT
1. Main session states the task and acceptance criteria.
2. A creator agent produces it (`game-designer`, `narrative-architect`, `art-director`, `developer`).
3. An auditor reviews it: `qa-engineer` for code, `red-team` for everything else. Report goes in `audits/`.
4. Creator fixes; auditor confirms. Main session records the result in `STATE.md`.
5. Code reaches `main` only through a pull request with `/code-review` and green tests.

Parallel work only when tasks touch different folders. Parallel code work uses worktrees.

## Layout
- `docs/design|narrative|art|audio|tech/` bibles and specs. `docs/decisions/` numbered ADRs (append-only).
- `game/` Godot project: `src/` scripts by system, `scenes/`, `data/` (data-driven content), `assets/`.
- `tests/` GdUnit4 tests. `tools/` simulators and validators (Python). `research/` reference studies.
- `audits/` audit reports. `prototypes/` throwaway experiments, never imported by the game.

## Commands
- Run tests (headless): `godot --headless --path game -s addons/gdUnit4/bin/GdUnitCmdTool.gd --run-tests` (once GdUnit4 is installed)
- Import check: `godot --headless --path game --import`
- Python tools: `python tools/<tool>/main.py`

## Code conventions
See `.claude/rules/gdscript.md` (loads automatically for `.gd` files). Prefer data-driven content in
`game/data/`, composition over inheritance, signals over hard references. No premature abstraction.

## Decisions
Record any decision that would be costly to reverse as an ADR in `docs/decisions/NNNN-title.md`.
