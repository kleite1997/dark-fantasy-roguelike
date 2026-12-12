# Project constitution

Dark fantasy tactical action roguelike RPG in 2.5D (HD anime 2D characters in isometric 3D battlefields),
with a summoning (gacha) system earned only through play. Engine: Godot 4.7.x, typed GDScript.
Combat mechanics are hypotheses under test (`docs/design/combat-variants.md`), not decisions.
Read `STATE.md` at the start of every session. Update it (via `/session-handoff`) before ending one.
Keanu has final authority on creative vision and strategy. Vision: `VISION.md`. Pillars: `PILLARS.md`.
What we refuse to do: `ANTI_GOALS.md`. **Build the game, not documents about it:** prefer a playable test
over a paper argument; write docs just in time, when the build needs them.

## Non-negotiables
- All player-facing text, UI, item names, lore and dialogue are in **English**.
- Original IP only. Study references for principles; never copy characters, story, maps, UI or assets.
- No real-money mechanics. Odds are always visible to the player; pity exists for every rare pool.
- Nothing is "done" because it was written. Done = passes its acceptance criteria and its audit tier.
- No tool becomes a required dependency before it is verified in `docs/tech/tool-verification.md`.
- Never fabricate test results, audits, scores or tool capabilities. If something was not run, say so.
- Ask before: installing anything, adding MCP servers, changing permissions, pushing to `main`, deleting files
  outside `prototypes/`, or anything that costs money.

## Workflow
RESEARCH -> PLAN -> IMPLEMENT -> TEST -> AUDIT -> FIX -> RETEST -> DOCUMENT, scaled to the task.
The main session sets acceptance criteria and an **audit tier** when it starts a task:

| Tier | Examples | Audit |
| --- | --- | --- |
| T0 trivial | typo, rename, config tweak | hooks (lint/tests) only |
| T1 standard | most features and content | creator runs tests + replay/screenshot; note in PR; no report file |
| T2 important | new system, architecture, canon change, economy rule | one independent auditor (`qa-engineer` for code, `red-team` otherwise), short report in `audits/` |
| T3 gate | milestone exit, vision/pillar change, anything legal or monetary | `red-team` multi-lens review + Keanu decides |

No agent approves its own work at T2/T3. Code reaches `main` only through a PR with green tests
(`/code-review` from T1 up). Parallel work only when tasks touch different folders; parallel code uses worktrees.
Visual claims need evidence from the pipeline in `docs/tech/visual-validation.md` (replay, screenshot, video).

## Layout
- `docs/design|narrative|art|audio|tech/` bibles and specs. `docs/decisions/` numbered ADRs (append-only).
- `game/` Godot project: `src/` scripts by system, `scenes/`, `data/` (data-driven content), `assets/`.
- `game/tests/` tests (dependency-free runner until GdUnit4 is verified). `tools/` simulators and validators (Python). `research/` reference studies.
- `audits/` audit reports. `prototypes/` throwaway experiments, never imported by the game.
- Root: `STATE.md`, `BACKLOG.md`, `KNOWN_ISSUES.md`, `PLAYTESTS.md`. Production: `docs/production/` (milestones, metrics).

## Commands
- Run tests (headless): `godot --headless --path game res://tests/run_tests.tscn`
- Full check (tests + M0 and Combat Lab replay determinism, `--render` adds screenshots): `python tools/check_poc.py --godot <path-to-godot> [--render]`
- Play a replay: `godot --path game -- --replay=res://tests/fixtures/lab_A.replay.json` (M0 PoC: add `res://scenes/main.tscn` after `--path game`)
- Record a playtest replay: `godot --path game -- --record=C:/path/fight.replay.json` (stamp the build first: `python tools/stamp_build.py`)
- Import check: `godot --headless --path game --import`
- Python tools: `python tools/<tool>/main.py`

## Code conventions
See `.claude/rules/gdscript.md` (loads automatically for `.gd` files). Prefer data-driven content in
`game/data/`, composition over inheritance, signals over hard references. No premature abstraction.

## Decisions
Record any decision that would be costly to reverse as an ADR in `docs/decisions/NNNN-title.md`.
