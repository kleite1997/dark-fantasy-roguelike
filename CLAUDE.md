# VAELORN: working rules

VAELORN is a dark fantasy action RPG for Windows: one open region (the Vale), camera behind the hero, low-poly 3D drawn as
pixels. The hero is Aurel, a man by day (the Hunter, code name Reeve) and the Wolf by night. Engine: Godot 4.7.2, typed GDScript.
Bodies and animation are made in code: no Blender, no clips. Keanu has final authority on creative vision and strategy.
**Build the game, not documents about it.** He judges by eye and by playing, so show films and builds.

The repository began as a tactical roguelike with party and gacha (`VISION.md`, `docs/design/combat-variants.md`, ADRs 0003 to 0014).
What becomes of those ideas is Keanu's open decision: do not build on them, do not delete them.

## Start here, and read no more than the task needs
1. **`docs/INDEX.md`**: which file or skill holds what, and on which branch. Open only the rows your task touches.
2. The state of your own piece of work: its file in project memory. Local sessions: `docs/production/state/`, then `STATE.md`.
   `STATE.md` is long until it is next rewritten: search it, do not read it whole.
3. **`docs/APPROVED.md`** before changing anything Keanu has already seen.

**`main` is far behind the game.** The game lives on the joint branch named in `docs/INDEX.md`: start your branch from there, then run
`git merge origin/main`, or you lose these rules (that branch may still hold the old ones). Skills that exist only on the joint branch are not
listed when a session starts; read them in `.claude/skills/` after the checkout.

## Non-negotiables
- All player-facing text, UI, item names, lore and dialogue are in **English**.
- Original IP only. Study references for principles; never copy characters, story, maps, UI, poses, code or assets.
- No real-money mechanics. If summoning ever returns: odds always visible, pity in every rare pool.
- Nothing is done because it was written. Done = meets its acceptance criteria and its audit tier, with evidence.
- Never fabricate results. Say what was not run. Cloud frame rates are never quoted as Keanu's PC.
- Never change a test, limit or tolerance so that a wrong result passes. A limit changes only with a written reason in the commit.
- Nothing approved is replaced by a trial. Trials sit behind a flag or in their own scene until Keanu approves them by eye.
- No tool becomes a required dependency before it is verified in `docs/tech/tool-verification.md`.
- An accepted ADR in `docs/decisions/` is never edited: write a new one that supersedes it.
- Ask before: installing anything, adding MCP servers, changing permissions, pushing to `main`, deleting files outside
  `prototypes/`, or anything that costs money.

The hooks in `.claude/settings.json` do **not** run in cloud threads (checked 2026-12-29). There these rules hold only because you keep
them; run `python tools/check_workflow.py` before you push.

## Workflow
Anything above a trivial fix follows the skill `ship-feature`: goal, systems touched, decisions, acceptance criteria, tests, small
steps, audit, fixes, **second look at the fixes**, evidence. Scale it to the tier:

| Tier | Examples | Check |
| --- | --- | --- |
| T0 trivial | typo, rename, config tweak | tests |
| T1 standard | most features and content | creator runs the suites it touches + film or screenshot; no report file |
| T2 important | new system, architecture, canon change, economy rule | one independent auditor (`qa-engineer` for code, `red-team` otherwise), report in `audits/`, then the fixes looked at again |
| T3 gate | milestone exit, vision or pillar change, anything legal or monetary | `red-team` with several lenses + Keanu decides |

No agent approves its own work at T2 or T3. Threads do the creating; subagents are for independent audits, not for passing work along.

## Working beside other threads
- One owner per folder at a time; owners are in project memory. Before touching a file another thread is changing, ask that thread.
- Own branch, small commits, one purpose each. **Commit and push before every long test run**, and at least once an hour: a session can
  stop at the usage limit, and what was not pushed cannot be reached by anyone else.
- A change of game numbers is its own commit and says so in its first line.
- Next free ADR and known-issue numbers, over all branches: `python tools/check_workflow.py --next`.
- Only the thread that makes the joint version writes `STATE.md`. Threads write their file in project memory; local sessions, which cannot
  reach it, write `docs/production/state/<work>.md`.
- Code reaches `main` only through a PR with green tests. End a session or a phase with the skill `session-handoff`.

## Commands
- Tests (headless): `godot --headless --path game res://tests/run_tests.tscn` (while fixing: `-- --only=arts,guard`)
- After adding a class file: `godot --headless --path game --import`, or the tests hang
- Before a joint version: `python tools/check_poc.py --godot <path-to-godot> [--render]` (suites and replays), then the audits that can fail:
  `yard_audit`, `body_audit`, `regress_audit` (commands at the top of each file in `game/tests/`). `ground_audit` always ends red on known faults: compare its
  rows. The rest only print: read them
- Rules of this file that a script can check: `python tools/check_workflow.py`

## Code
`.claude/rules/gdscript.md` loads with `.gd` files. Structure of the game: `docs/tech/architecture.md`.
