# Workflow of VAELORN: adversarial review (T2)

- Target: branch `claude/project-thread-sm72x4` against `origin/main` (CLAUDE.md, INDEX, APPROVED, architecture, roadmap, quality bar, retro, two skills,
  three agents, gdscript rule, handoff hook, `check_workflow.py`). Author: the thread of that branch. Reviewer: red-team, 2026-12-29.
- Lenses: technical, production. Facts compared with the joint branch `8848345`.
- Method: **reading only.** No shell, so no script, test or git command was run. Claims about project memory were not checked.

## Verdict: PASS WITH FIXES
0 critical, 2 high, 7 medium, 6 low. H1 and H2 before the merge: with them open, the new rules are missing where the work happens and
`APPROVED.md` promises protection that is not there.

## High

**H1. Following the first instruction removes the new rules.** `CLAUDE.md`: "The game lives on the joint branch ...: start your branch from there."
The joint branch has the old `CLAUDE.md` ("tactical action roguelike ... gacha", "Read `STATE.md` at the start of every session"), the old
`session-handoff`, and no `docs/INDEX.md`, `docs/APPROVED.md`, `ship-feature` or `tools/check_workflow.py`. After the checkout, the paths and the
command the rules name do not exist, and the file on disk contradicts them. No file here says so.
Fix: agree with the owner of the joint branch to merge this commit there as well as into `main`, at a quiet moment. Until then, say in `CLAUDE.md`
that these files are read with `git show origin/main:<path>`.

**H2. `APPROVED.md` says suites hold things they do not test.** Header: "a suite of `run_tests` fails when the thing breaks." Read in `game/tests/`:
- World stops 1, 3, 4, 6, 9, suite `impact`: every check compares with the same table (`impact_test.gd:82, 96, 98`). Change `impacts.json:11` to other numbers and it stays green.
- "Iron Verdict is vertical and breaks posture; both hit in a line", suite `arts`: no check on its shape, its posture or the line. Only the order of the charge's steps is held (`arts_test.gd:199`).
- Walks, idles, head steady, suite `skeleton`: it holds gaps between limbs, stretch, joints, slip and hands outside the clothes, not walk C, the idles or the head.
Someone can break an approved thing, see green and report it safe. Fix: write per row what the suite holds and "eye" for the rest; add the three cheap
checks (the five stops, Verdict's posture, who is hit beside the line), each seen to fail once.

## Medium

**M1. The ADR check cannot see the current game's ADRs.** `check_workflow.py:58` compares with `origin/main`, which stops at 0009. ADRs 0011 to 0022
appear as "A" however often they are rewritten, so the append-only rule is unguarded for 0015 to 0022. Also `git()` returns "" on any error
(line 19), so a missing `origin/main` or merge base passes: a check that cannot fail. Uncommitted edits are not seen either.
Fix: compare each ADR in the working tree with its version on the joint branch, and report BROKEN when git fails.

**M2. "Everything" is not everything.** `CLAUDE.md`: "Everything, before a joint version: `check_poc.py`". That script runs two suites and replays, and none of the
`*_audit` tools. So nothing in Commands runs `ground_audit`, `yard_audit`, `body_audit` or `regress_audit`, which can fail and which `quality-bar.md` and `APPROVED.md` rely on.
`run_tests` without `--only` also leaves out the suite `vigil` (`run_tests.gd:33` against 72 to 92), 27 checks of The Last Sin on trial.
Fix: list the four audits beside `check_poc.py` as the check for a joint version; tell the joint thread about `vigil`.

**M3. `ground_audit` is probably red already.** `APPROVED.md` gives it as what holds the planted feet. Its limit for a hanging foot is 0.06 m and stairs are in the default
run (`ground_audit.gd:9, 14, 53`); the joint `STATE.md:162-163` reports up to 0.16 m on stairs, in the six approved skills too. An alarm that always rings holds nothing. Not run.
Fix: run it. If red, name the known exceptions with a written reason, or cite `--on=flat`.

**M4. Who writes `STATE.md` has two answers.** `CLAUDE.md`: "Only the thread that makes the joint version writes `STATE.md`." `session-handoff`: local sessions "write
the same seven lines under their work's heading in `STATE.md`." The second also breaks "one line per piece of work", 80 lines. This is how the file reached 238.
Fix: name the local exception in both places, or give local sessions `docs/production/state/<work>.md`. Let `check_workflow.py` note a `STATE.md` over 80 lines.

**M5. The handover leaves its own last edits unpushed.** `session-handoff` pushes in step 1, then edits ADRs, `KNOWN_ISSUES.md`, `APPROVED.md` and skills in step 3, and ends
with the check in step 4. Its step 1 says that what is not pushed "does not exist for anyone else". Fix: move commit and push to the end, after the check.

**M6. Approved things have no fixed reference.** Seven rows cite "joint branch" or "in the game", which move with every commit. If a later commit spoils the thing, the
reference is spoilt too, and the film of "before" cannot be made. No row has the date of his word, and local sessions cannot reach the memory that does.
Fix: a commit and a date per row, as the walks already have (`2f27f05`).

**M7. A completion criterion that does not exist.** `roadmap.md` step 2: "limits of `anatomy_audit` met"; `quality-bar.md` says the same. The tool has none: it prints and
says it is for "a test that has limits of its own" (`anatomy_audit.gd:91, 136`). The limits are in `anatomy_test.gd` (`HELD`, 11 moves) and `room_test.gd`.
Fix: cite those, and KI-010, KI-011 and KI-018 as what is open.

## Low
- **L1.** `retros/2026-12-29.md`: "audit the fixes was not [followed]" and second looks "now 0 noted". The joint-movement audit has a section "State of the last audit's findings",
  which found three fixes without a test (its M4). That is one, and good evidence for the new rule. Fix the count.
- **L2.** `architecture.md`: the man's chain leaves out two links. It is `HeroPierced > HeroOath > HeroKnight > HeroRig`. Those two look rejected and are in use; add them to that warning.
- **L3.** `developer` ("Use for any code in game/") and `game-designer` (tactical game, gacha) still invite delegation that `CLAUDE.md` rules out ("Threads do the creating").
  INDEX does not mention either. `developer` also has `isolation: worktree`; check that the worktree does not start from `main`, which has no Vale.
- **L4.** The old rule "Odds are always visible to the player; pity exists for every rare pool" is gone from `CLAUDE.md`. `ANTI_GOALS.md` keeps the odds, nothing found keeps the pity.
  Harmless while there is no gacha, but it was a non-negotiable: tell Keanu.
- **L5.** `ANTI_GOALS.md:19` and `BACKLOG.md:3` still demand `/scope-guard`, which the retro says never existed. `README.md:3-5` still presents the tactical game and sends readers to `STATE.md`.
- **L6.** `check_workflow.py` without `--next` does not fetch, so a number taken twice since the last fetch passes. Fetch there too, or say so in the output.

## Checked and right
- 22 audit tools (with `audit_m1_combat`), 17 without an exit code. 18 reports of 27 to 29 December, 17 independent, none a clean pass. State not covered by the replay: 5 reports.
- Simulation chain, file owners in `architecture.md`, suite names in `APPROVED.md`, sound ADR numbers, `--only=`, the parry window (held by `guard_test.gd:93`).
- ADR 0021 supports "looks of the lid bearer and the nail thrower" as approved.
- The script on Windows, by reading: line endings, slashes and encoding are handled. No fault found.
- Nothing in the commit touches game code, so it does not disturb the prologue, The Broken Second or animation work.

## Not checked
Counts that need git (309 commits, 64 of 235 merges), sizes in KB, "13 of 17" and "4 of 17", PR 21, project memory, Keanu's messages, and anything that needs a run.

## Second look (qa-engineer, 2026-12-29)
Range `7af918a..b1cbf53`, facts against `8848345`. `check_workflow.py` was run in a throwaway clone with a local origin, and once here. No game suite was run.
**Verdict: PASS WITH FIXES.** Nothing high is left. N1 and N2 are medium; fix both before the merge.
- **H1 gone.** `b1cbf53` merged into `8848345` without conflict, and `CLAUDE.md`, `INDEX.md` and `session-handoff` come out as here. The rule only works once this is in `main`.
- **H2 gone as a promise; the three checks are still unwritten** (listed as debt in `architecture.md`). Low: the row "Walks" credits `skeleton` with joints, stretch and
  slipping feet, but `skeleton_test.gd` measures those only in the Wolf's gallop. For the walks it checks only cloth over the hands.
- **M1 gone.** On a branch off the joint branch with this merged, ADR 0018 edited or deleted, committed or not, is BROKEN; so are 0007 and an edit on a detached HEAD.
  Low: once the edit is pushed to the joint branch it passes, and `fetch` has no `--prune`, so a joint branch deleted on GitHub passes in an old clone (after a prune: BROKEN).
- **M2 gone.** The three audits listed do exit 1 on a fault; `vigil` is noted as debt. Low: "The rest only print" is not true of `ground_audit`.
- **M3 gone as a false promise; the audit is still red.** Claim confirmed: 33 of 102 rows, one on flat (man, light, floats 0.062), counting the first `sinks` number as
  the tool does. Low: `quality-bar.md` blames only "slopes and stairs already known" and leaves the flat row out.
- **M4 gone in the text**, and the note over 80 lines works (238 on the joint branch). The new folder breaks the check: N1.
- **M5 gone**: commit and push come last. The new order opens N2.
- **M6 gone.** All four commits exist and are in `8848345`; the five stops are the same at `1dc3b20`. The dates of his word were not checked (project memory).
- **M7 gone.** `HELD` is in `anatomy_test.gd`, both suites are in the default run, and the three KI ids exist on the joint branch.
- **L1 gone. L2 gone**: chain right; 18 unreached scripts, 150,411 bytes, counted again. **L4 gone** in the file; whether Keanu was told is not known. **L5 gone.**
- **L3 half gone.** Both descriptions are narrowed. Nothing tells `developer` that its worktree may start without the Vale; where it starts was not tested.
- **L6 gone for committed work**: it fetches, and says so when it cannot. Uncommitted ADRs: N2.

New:
- **N1, medium. The check fails for everybody.** `CLAUDE.md` and `INDEX.md` name `docs/production/state/`, which is on no branch, so `python tools/check_workflow.py` on
  the clean `b1cbf53` prints two BROKEN lines and exits 1. It is the alarm that always rings again. Fix: commit a short `README.md` there; with one it exits 0 (tried).
- **N2, medium. A number used twice passes where the skill runs the check.** `session-handoff` step 3 checks, then commits; `check_workflow.py:77` reads `HEAD`. A new
  `docs/decisions/0018-twin.md`, untracked: "passed", exit 0. The same file committed: BROKEN. Fix: read the names in the working tree for `here` and `numbers`.
