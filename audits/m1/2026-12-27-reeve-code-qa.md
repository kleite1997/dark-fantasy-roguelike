# The Reeve (man with fork, wolf with fork): independent code audit (T2)

- Target: `git diff e568b1b HEAD -- game`, HEAD `58822d9`, branch `claude/project-thread-lzmak4`, plus the planned swap in `vale_lab.gd`.
- Author: main session (Claude). Reviewer: `qa-engineer`. Date: 2026-12-27. Nothing was fixed. Probes ran in copies under `/tmp/qa`.

## What was run
| Check | Result |
| --- | --- |
| Tests, fresh copy after `--import` | 233 passed, 0 failed |
| Tests, real checkout without a new import | never start: `Identifier "ReeveTest" not declared`, and Godot does not quit (finding 9) |
| Existing Pierced, `e568b1b` against HEAD: vale replay (4200 frames), bot (6000 frames) | same final `STATE_HASH` in both: his rules are unchanged |
| Swap `ReeveSim` / `KnightsView("reeve")` in `vale_lab.gd`: vale replay twice, 4 bot runs (nightfall, a careless run, two trees with ultimate charged) | no script errors; replay hash the same twice |
| `ReeveSim`, 6 seeds, 6000 ticks of random commands, twice each | same every tick; no NaN |
| `ReeveSim` with and without the view, 3 seeds, 3000 ticks, one death, nightfall and dawn | same: the view does not touch the rules; no NaN in joints or cloth |
| Breaking `ReeveSim` on purpose (no landing of the chain on big ones, no burst, no fading, no chain cooldown) | still 233 passed (finding 6) |

## Findings
Confirmed by running unless marked "read".

| # | Severity | Finding | Suggested fix |
| --- | --- | --- | --- |
| 1 | high | **The chain ignores walls and height.** 5 of 5 walls tried: a husk is dragged through, and he himself is pulled through to a bearer. Last tick of the pull moves the whole gap left (`reeve_sim.gd:191`), which jumps past `push_out`. `_throw` never asks `_walled` or height: a husk 6 m above was snared (`werewolf_sim.gd:131`, `:297`). The Vale has not shipped this move before. | In `_throw`, skip who is `_walled` or more than about 2.8 m up or down. In `_haul`, cap the step (about 0.35 m) and let go when blocked. |
| 2 | medium | **A hit robs the wolf of his third blow.** `_hurt` restores the action but not `combo`, which the parent set to 0 (`reeve_sim.gd:131`). Third blow on a Warden: 52.6 damage, 32.9 if hit before it lands; `reaved` says combo 0, so the view changes to the first blow halfway (read). | Save and restore `combo` with the rest. |
| 3 | medium | **"Third Swing" (45 embers) does nothing for the fork at night.** `ReeveSim._reap` (`:86`) never reads it. Foe behind: 0 damage with and without the node; claws with the node 26. By day it works. | `whole = last and has("third_swing")`: all round, x1.6, as the claws do. |
| 4 | medium | **"driven" fires at nightfall and never at dawn.** `DRIVEN` is 97, but the new change swaps bodies at 104 (`pierced_sim.gd:18,49`, `knights_sim.gd:10`). At tick 97 of nightfall come a ring, a flash, a slam and 9 held ticks meant for a sword going in at dawn. | Measure it from `swap`, or do not emit it in `KnightsSim`. |
| 5 | medium | **Slow machines pay for the body several times.** `hero_view.gd:64-76` now runs the whole rig and cloth once per missed tick, up to 6 a frame. Headless here: 3.9 ms at one tick a frame, 18.1 ms at four. It makes a slow frame slower, and it applies to the current hero too. | When more than one tick is behind, move joints for all but simulate cloth only for the last, or cap at 2. |
| 6 | medium | **No test covers the man's new rules.** `reeve_test.gd` has nothing on chain, big ones, stir, burst, fading, cooldown, death, bell, saving, tree, ultimate or determinism. | Run `PiercedTest`'s `_in_the_vale`, `_tree`, `_rite`, `_repeat` and `_walls` ideas on `ReeveSim`, and add chain, burst and hit-during-third tests. |
| 7 | medium | **The swap needs more than two lines.** Read: the "drew" hint never shows because he never draws, so nobody is told about the chain (`vale_lab.gd:276`); the night hint still says claws and "round the sword" (`:275`); HELP says "F the sword" (`vale_hud.gd:10`), the tree "The sword and the claws". `turn_far` 3.3 and `turn_side` 0.62 are set only in `hero_demo.gd`. `ValeBot._third` (`vale_bot.gd:97`) would throw the chain at arm's length. | Change these with the swap; hang the day hint on `pointed` or `shafted`. |
| 8 | medium | **He can kill who hangs on the fork.** `_pierce` (`werewolf_sim.gd:220`) allows for a broken foe and a critical, not for Honed Edge, Blood Price or Executioner. With one of them and a critical, husk and bearer die on the first thrust; against a bearer he then wrenches a body no longer there. | Limit damage after the multipliers, or divide by them. |
| 9 | medium | **Tests hang when the class cache is old.** The checkout's `.godot` did not know `ReeveTest`; the run stayed open until it was killed (110 s). | Let `check_poc.py` run `--import` first and fail on `Parse Error`. |
| 10 | low | At dawn the fork jumps 0.58 m from his back to his hand at tick 124. `BodyChange` ends there (`change.gd:9`), so the slow handover planned for 156-168 (`knights_view.gd:302`) never plays. | Keep calling `_carry` until 168, or hand it over before 124. |
| 11 | low | `_fill` (death, bell) leaves `chain_wait`, `forked`, `stuck`, `snared` and `combo` as they were. `chain_wait` also stands still all night. Ultimate pressed during the lift leaves `stuck` set and the slam and burst never come. No harm seen, but it is old state in a new life. | Clear them in `ReeveSim._fill`, `stuck` and `snared` in `_ultimate`; count `chain_wait` at night. |
| 12 | low | The camera stays on his face until about tick 154-176 of the change, but he can move from 134 (`vale_lab.gd:310`). Read. | Leave no later than two thirds of `turn_len`. |
| 13 | low | `--way` means degrees in `hero_demo.gd:52` and a walk's name in `hero_reeve.gd:120`; `--hero=reeve --way=80` gives script errors. | Rename one, e.g. `--walk`. |
| 14 | low | `Stride._on` makes two lambdas per curve, dozens per tick; it is part of the man's 3.8 ms. Read, not profiled alone. | Plain index arithmetic. |

Cost of the hero alone, headless, one tick a frame, this machine: man 3.8 ms (Pierced 2.6), wolf 1.9 (Torn 2.8), change 4.0 with a worst of 6.4 (Pierced 2.6 and 3.3).

## Checked and clean
No unseeded randomness in the rules. No references to freed foes: they are ref-counted, and dead ones are filtered out. Divisions by distance in the pull, gait, cloth and tail are guarded. By day a save opens on the man (night was not saved in this session). Superseded looks: `HeroReeve` really extends `HeroGleaner`, `HeroBare` and `HeroMartyr` lean on their siblings, and `KnightsView` takes the shroud mesh from `HeroMartyr`, so `hero_gleaner`, `hero_martyr` and `hero_vigil` cannot be deleted yet.

## Not checked
Pictures and motion by eye, sound by ear, real GPU or frame rate, Keanu's PC, exports, balance against Wardens and the Sexton beyond a crude script, other replays (Combat Lab, Horde), `check_poc.py`.

## Verdict
**Pass with fixes.** Fix 1 to 4 and 7 before the swap; 6 with it. 5 before it is played on a weak machine.

## Follow-up by the author (main session, 2026-12-27; not re-audited)
| Finding | Done |
| --- | --- |
| 1 to 4, 8, 11, 13, 14 | Fixed; 1 to 4, 8 and 11 have tests in `reeve_test.gd` |
| 5 | Cloth and chains skip all but the last two caught-up ticks (`HeroRig.hangs`). Cost not measured again |
| 6 | Tests added for chain, burst, fading, walls, death, bell, saving, Third Swing, ultimate and repeatability |
| 7 | Swap made in `vale_lab.gd`, with hints, HUD help, tree text, camera and bot |
| 9 | `check_poc.py` imports first and stops on a parse error |
| 10 | Fixed; looked at in stills of a dawn in the Vale |
| 12 | Left: the camera timing is part of the change Keanu approved |

Also found: "all round" was 360 degrees and a rounding let whoever stood exactly behind go free; now 400, for the Pierced too.
