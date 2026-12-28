# QA: combos, passages, reach (T2)

- Date: 2026-12-28. Commit: `e431a26`, branch `claude/project-thread-spz2j8`. Auditor: independent, wrote none of this code.
- **Verdict: PASS WITH FIXES.** No critical or high finding. The first medium finding breaks an owner rule in normal play.

Answered in the commit after this report: M1 (thrusts no longer grow with reach), M2 (riposte 2.45 m), M3 (the press tick is judged now), L2 and L4 (comments), L6, L7. M4 stays open.

## Findings

### Medium
**M1. With Long Haft, Guard Piercer hits further than its drawn iron.** `game/src/vale/arts/arts_sim.gd`, `reached()`:
`far = b.reach * _reach()`. `long_haft` (`game/data/vale/skill_tree.json:5`) adds 15 % to `scythe_area`, which is part of `_reach()`
(`hound_sim.gd:52`). No view under `src/vale` uses that stat, so the pole is drawn the same length.
Reproduced by setting `stats.area` on a standing foe (metres to his near side): at 1.0 it hits at 4.6 and misses at 4.8; at 1.2 it still
hits at 5.2. For the real 1.15 the count is 2.65 to 3.05 m, 0.40 m of air (calculated, not run). The scaling is older than this work and
applies to every blow, but the rule "damage only where the weapon touches" is new. Fix: leave this thrust out of the scaling, or draw the pole longer.

**M2. The riposte still counts further than its points.** `game/data/vale/rules.json:16`, reach 2.85. `blow_audit`: 1 of 8 hits is in the
air, 0.48 m short at 3.7 m straight ahead; the furthest that touches is 3.3 m (steps of 0.4 m). Commit `2361490` says it "counts as far as its points".

**M3. `transition_audit.gd` never judges the tick on which a command takes effect.** `_pass()` and `_alone()` loop from `i = 2`;
`seen[0]` is the pose at the press, so the step `seen[0]` to `seen[1]` is skipped. That is where a missing passage would snap.
Reproduced with a scratch subclass that kept two earlier poses: over the limit on that tick in 180 of 1036 wolf passages and 37 of 544 of the man's.
All 25 worst wolf cases are flinches (`hurt`, an intended jolt) or turns; the worst from a real command among the man's 25 is light to light, 1.7 times.
So the passages look sound there, but this tool cannot show it. A snap spread evenly over two ticks also scores 0 (`_jump`; by reading).

**M4. Jumps remain in passages, by the tool's own measure.** Run with `--met`. Wolf: 26 of 221 pairs; worst run to jump (left fist 0.54 m in a tick, 6.8 times the
limit), dash or run to light or heavy (right forearm 0.37 m, 5 ticks after). Man, partial run: 36 of 176 pairs; worst light2 to light
(right fist 0.25 m), light to art2 (left fist 0.20 m). To be judged by eye in a film.

### Low
- **L1. `blow_audit.gd` cannot judge the shove or waves.** `_air()` measures the points and the shaft from the hand to them. The shove
  strikes with the butt, so 12 of 12 are reported "in the air". Earthbreaker's wave is compared with iron too (30 of 72). Leave these out or measure the right end.
- **L2. `ReeveSim._fits` does not do what its comment says.** It lengthens the step by 15 % whenever someone is near and ahead, not only when
  the points would fall short, and ignores its argument. Only with `true_iron`. Its numbers (1.15, 2.4, 1.6, 0.5, `NEARBY`) are in code, not `game/data`.
- **L3. `true_iron` covers less than its comment says.** Moves missing from `iron.json` return INF: hew, claws, third, riposte, shove,
  `earthbreaker`, `beast_strike`, `guard_piercer`.
- **L4. `--true-iron` changes the rules and nothing found in `src/` or `tools/` records it in a replay.** A replay made with it would drift without it (by reading).
- **L5. `reach_trial.gd` prints "drawn points as it lands: 2.18 m"**, but takes it at point-blank range, on the tick that foe is hit, before the thrust is
  fully out. The trial rows then aim for 1.93 m, not the game's 1.8. The "in the game" rows are not affected.
- **L6. `state_string()` leaves out `met`, `dodged_ago`, `slipped_ago`, `changed_ago`**, which now decide what opens; a desync there shows only later.
  `_fill()` does not reset them either. No wrong behaviour reproduced.
- **L7. `WolfRig.tick` starts a passage only when the move's name changes**; the man also does when the same move begins again. By reading, not reproduced.

## Rules checked
| Rule | Result |
| --- | --- |
| Step fitted by at most 15 % | Holds: 2.07 m walked at most, of 1.8 |
| Reach about 4.6 m | Holds without Long Haft: hit at 4.6, miss at 4.8. 5.8 on someone running in |
| No homing or teleport | Holds: the fit only scales a walked step, through `_carry_him` |
| Damage only where the weapon touches | Guard Piercer 0 of 30 in the air at base stats; fails with Long Haft (M1) |
| Parry 10 ticks | `window` is 10; guard suite passes |
| Hit ticks unchanged | Holds: 0 of 504 throws differ; no `first`/`last` of an art's blow changed |
| Balance with `true_iron` off | Holds: same hits and damage in all 504. The only change in `rules.json` is the riposte's reach. 51 wolf heavy throws end elsewhere: the leap from another branch |
| Determinism | Holds: 900 ticks of mixed input give the same state each tick, repeated and with or without drawing |
| `iron.json` is current | Holds: measured again, no value more than 0.05 m off |

Change of body: the man's old passage was still running when he came back, but 3 cm from the new pose at the hips, while the wolf was the body shown.
No drawn body turned more than 60 degrees in a tick in the passages run. No dead code found beyond the unused argument in L2.

## What was run
From `game/`, Godot 4.7.2 headless, with `timeout -s KILL`:
- `res://tests/run_tests.tscn -- --only=arts,combo,guard,reeve,pierced,vale`: 310 passed, 0 failed.
- `res://tests/run_tests.tscn -- --only=skeleton,wall,impact,sync,room,ground,anatomy`: 240 passed, 1 failed (the known `room: headsmans_reap, no hand is pressed into him`).
- `iron_measure.tscn -- --dry`, compared with `iron.json`.
- `reach_trial.tscn -- "--try=in the game"`.
- `blow_audit.tscn`: a full run was killed at 500 s; completed in parts for every blow of both bodies except the man's `third`, which recorded no hits.
- `transition_audit` through the scratch subclass, `--met`: wolf `--every=10`, all pairs; man `--every=16`, to light, heavy, art1-3, dash, guard, turn only.
- Scratch scripts, since deleted: 504 throws (light, heavy, third; both bodies) here and at `30ffcd1`, the parent of `710f4e4`; Guard Piercer by
  distance and `area`; determinism; change of body.

## What was not run
Replays and `tools/check_poc.py`; any rendered film or screenshot (visual findings are numbers only); the other `reach_trial` rows; the man's transitions into
idle, run, third, jump, hurt and change; the balance of blows with `true_iron` on; death and respawn in the middle of a passage; frame times.
