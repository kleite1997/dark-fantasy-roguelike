# Anatomy, clearance and footing: code audit (T2)

Date: 2026-12-28. Auditor: qa-engineer (did not write the code). Target: `c25c0db`, compared with `b21d89a`.
**Verdict: pass with fixes.** The solver does what it claims in the open and never reached the rules. Fix M1 to M3 before merge, or log them
in `KNOWN_ISSUES.md`. By CLAUDE.md the branch cannot go to `main` while a test is red.
No critical or high finding in the audited code. H-out below is older than this work.

## Findings

### Medium
**M1. The red test measures the wrong thing; the same check passes worse bodies.** `game/tests/room_test.gd:109`:
`close[0] > minf(0.16, close[1] - 0.07)`. The bar is the distance *without* BodyRoom less 7 cm, so the worse the pose, the lower the bar.
Wrist to the middle of his trunk:

| Case | with walls | without BodyRoom | result |
| --- | --- | --- | --- |
| headsmans_reap | 0.10 | 0.17 | FAIL |
| light | 0.08 | 0.12 | pass |
| wolf light | 0.07 | 0.10 | pass |
| headsmans_reap, `--solver=off` | **0.02** | 0.08 | **pass** |
| light, `--solver=off` | **0.01** | 0.01 | **pass** |

Turning the solver off makes the red test green. Beside a wall hands still get within 7 to 10 cm of the axis of the trunk: that is a real
fault, on more blows than the one that is red. Use a fixed depth (`Anatomy.crossings`), not a relative one.

**M2. No test guards the claim itself.** With `--solver=off`, `--only=anatomy,room,guard,arts` gives 216 passed, 4 failed: two unit checks on
an isolated `Clearance`, and `no hand is pressed into him` for guard_piercer and heavy. Nothing fails for any move in open ground, nothing
checks "admits", reach, or a hand on the pole. `anatomy_audit` prints and always exits 0. Suggested: `Anatomy.crossings` over a few moves with
a limit, blade reach against fixed numbers, and every move of both bodies listed in "admits" or in a list of known exceptions.

**M3. The solver does not know that Driving Thrust wounds on ticks 8 and 17.** `werewolf_sim.gd:11` (`RIP = [8, 17, 30]`) against
`hero_reeve.gd:126` (`"drive": Vector2(27, 33)`). There it uses the loose limits (hand 20 cm, pole 0.6 rad) instead of those for cutting
(5.5 cm, 0.10 rad). Measured effect of the solver today is small, 2 cm on tick 8 and 5 cm on 17, but nothing holds it there.

### Low
- **L1. NaN that never leaves.** `clearance.gd:176` divides by `arm.length_squared()`. If the deepest point of the pole is exactly the grip it is
  0/0: `_spin` becomes NaN for good and the pole silently stops turning for that body. Reproduced only with made-up input (pole centred on
  the grip, on the axis of the chest). In the game: 0 NaN in 3,600 ticks. Fix: `maxf(0.0001, ...)`.
- **L2. `Clearance.elbow` with the wrist on the shoulder** calls `rotated` on a zero axis (9 engine errors in the unit probe, result finite).
- **L3. The left hand's offset freezes while it holds the pole.** `hero_reeve.gd:441`, `wolf_reeve.gd:609`: `out("l")` is not called then, so
  `moved["l"]` keeps its value and is used again on release. Seen in 6,000 ticks: 7 times, worst 5.7 cm after 103 ticks. It fades in with
  `free`, so no jump. The body not on show keeps its offsets through a transformation too (up to about 8 cm). Clear both.
- **L4. More trembling.** Shakes in the `chain` case of `anatomy_audit`: man 16 without the solver, 32 with it; wolf 20 and 28.
- **L5. Rules loosened with the change.** `room_test.gd:6` allows 10 cm more between two walls; `ground_audit.gd` now measures a sole by the
  nearest way out, not by height. Both are explained in the code, but older numbers cannot be compared.

## A move missing from "admits"
Every move of both bodies is listed and every name listed exists. A copy under an unknown name is left alone, after a fade: what the solver
was doing before melts in the first ticks (headsmans_reap at most 2 mm, last on tick 2; earthbreaker 5.9 cm on tick 2, gone after tick 8;
drive 8.3 cm on tick 3). It fails safe, and silently.

## Reach of the drawn blade, farthest horizontal point from him in the stroke window (metres)
| Move | ticks | b21d89a | solver off | c25c0db | change |
| --- | --- | --- | --- | --- | --- |
| riposte | 8-12 | 2.454 | 2.467 | 2.469 | +0.015 |
| drive | 27-33 | 1.885 | 1.886 | 1.897 | +0.011 |
| skewer | 20-28 | 2.255 | 2.274 | 2.290 | +0.036 |
| headsmans_reap | 21-32 | 2.521 | 2.551 | 2.560 | +0.039 |
| earthbreaker | 46-52 | 2.722 | 2.742 | 2.746 | +0.024 |

All 22 moves with a stroke window: -0.011 to +0.053 m, except guard_parry (+0.101, not a wound). So "unchanged" holds to about 5 cm.
On single ticks it does not: **drive, tick 8: 2.16 before, 2.38 now (+22 cm)**, tick 17: 2.18, then 2.13; riposte, tick 8: 1.74, then 1.97, but on
tick 11, when it counts, 2.45, then 2.47. Damage is counted by the rules, whose reach did not change in these moves.

## Simulation, replays, frame rate
- The same 3,600 ticks of input with no view, solver on, off and all: identical rules state on every tick. The run changed body 3 times and
  threw 7 arts, but no foe was hit, so it does not cover the exchange of blows. `terrain.footing()` is only called by the view.
- `check_poc.py`: all 9 replay determinism checks OK. It ends in CHECKS FAILED only because of the one red test.
- The body lives in ticks. With several ticks per frame it differs from 60 fps, as before this work: worst joint at 2 ticks a frame
  0.27 m (man) and 0.46 m (wolf), against 0.30 and 0.36 on `b21d89a`; mean for the wolf 8.1 cm against 4.7, so somewhat worse at 30 fps.

## What the solver gains, limb-ticks inside the body (off, then on)
riposte 70, 14; drive 45, 15; skewer 97, 26; headsmans_reap 165, 6; earthbreaker 116, 23; man's chain 973, 268; wolf's chain 757, 270.
Not clean yet: riposte has the pole 104 mm in his chest on tick 10, one before it counts; wolf's chain has a hand 183 mm in its chest.

## Outside this change, for Keanu (H-out)
Hits are counted with nothing touching: the owner asked for none. `blow_audit`, hits with more than 15 cm of air (before, after):
man light 14, 14 of 92; heavy 27, 24 of 57; headsmans_reap 17, 17 of 43; guard_piercer 0, 0 of 30; iron_verdict 6, 6 of 27;
wolf light 17, 18 of 100; heavy 14, 15 of 36; abyssal_fury 12, 13 of 38; earthbreaker 30, 30 of 72 (its shock runs along the floor, so air
is expected there). This work neither caused nor cured it.

## What was run
Godot 4.7.2 headless, one at a time, in worktrees of both commits; probes were scratch scripts, not kept.
- `run_tests.tscn -- --only=anatomy,ground,room,guard,arts`: 244 passed, 1 failed (`room: headsmans_reap, no hand is pressed into him`).
- `python tools/check_poc.py --godot godot`: 640 passed, 1 failed; combat audit 19 passed, 0 failed; replays as above.
- The same suites less ground with `--solver=off`; `blow_audit` on both commits; `anatomy_audit --only=` eight cases, solver on and off.
- Own probes: blade reach, NaN and stale offsets over 12,000 ticks (0 ticks with a part that is not finite), admits, rules, frame rate.

## Not checked
The cost of 0.1 and 0.4 to 0.9 ms a tick; the look of any of it (no render); `ground_audit`, `transition_audit` and the whole `anatomy_audit`;
hips on stairs beyond the `ground` suite; combos, turns, leap and camera, which are also in this range of commits; Keanu's PC.
