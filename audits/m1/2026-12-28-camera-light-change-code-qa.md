# T2 code audit: change of body, light and camera, benchmark, rename (merged branch, b95649b)

Auditor: qa-engineer, independent, 2026-12-28. Scope: `git diff 1dc3b20..HEAD` without `defence`, arts, impact, footing and
body_room (audited elsewhere), but with their interplay with the change of body. Godot 4.7.2, headless, Linux.

## Verdict: PASS WITH FIXES
The rule itself is sound: room is asked for before anything changes, he stays a man, can fight and guard, crosses nothing.
Fix M1 and M2 before the merge. Fix H1 and M3 before anybody draws a conclusion from a benchmark file.

## Run in this session
| What | Result |
| --- | --- |
| `python3 tools/check_poc.py --godot ~/tools/godot/godot` | ALL CHECKS PASSED: 560 + 19 tests, 0 failed; every replay hash equal twice, the Vale's included |
| `run_tests.tscn -- --only=wall,vale,reeve,guard,arts` | 275 passed, 0 failed |
| Fuzz: 88 runs of 900 ticks, 11 yard stations, 4 foes, random stick, blows, arts, guard, dodge, ultimate, nightfall and dawn | 173 changes: never in stone, never through it, shoulders fit at every swap, no guard in the wolf's body; 22 runs repeated, all identical |
| He runs into a passage as night falls, 120 phases (0.8 m and 0.6 m wide) | 120 changes, none where the shoulders do not fit |
| Every place in the Vale: 37,520 random spots a man can stand on | 5 have no room (2 chapel, 3 tower), so the change is practically never refused in the open |
| Real `vale.tscn` with a probe for the HUD; real `--bench` with a probe counting foes | see M1, H1, M3 |
| Save of 7 fields put in the new folder, opened by `vale.tscn`, closed | read and written back whole |
| The same save, then `--bench` | md5 unchanged: the benchmark does not touch it |

"In turn" steps over 0.12 m: 2 ticks (0.12 m, stairs), in the first ticks of a change begun at a run. Not a fault.

## High
**H1. The benchmark's "CPU ms" is not the average it says it is.** `bench.gd:96` adds `Performance.TIME_PROCESS` every
frame. Godot refreshes that once a second, with (from my knowledge of the engine source) the *longest* process step of that
second; it also already contains drawing, which is added again from the viewport. Reproduced: "night, nobody" reports CPU
12.26 ms a frame while the whole frame averages 1000/144 = 6.9 ms, which is impossible. All 10 cases show it (9.67 to
14.66 ms against about 6.9). Whoever reads it would blame the processor. Time the process step with
`Time.get_ticks_usec()`, as is done for `him` and `rules`, or drop the column.

## Medium
**M1. The words for "no room" are never seen when night falls on him in a narrow place.** `vale_lab.gd` `_say`: "nightfall"
queues its note in `_after`; "cramped" on the same tick writes its note at once; `_process` then runs `_after`, because no
change is running, and overwrites it. Reproduced in the real scene (`--yard="narrow passage"`, clock run to nightfall): from
the first frame the HUD shows "The dead see further in the dark", never "No room for the wolf here". Only the sparks and the
sound are left, and nothing says why he is still a man. It does show if he was in the middle of a blow at nightfall. Put it in
`_after` too, and test it in the scene: the sim test cannot see this.

**M2. A phial he is drinking is lost when the change begins.** `werewolf_sim.gd` `_pass_time` waits for blows, dodges and
jumps but not for `heal_t`; `begin_turn` sets it to 0. The flask was already taken. Reproduced: drinking 0 or 10 ticks before
nightfall, flasks 4 -> 3, hp stays 20 (at 25 ticks before, it heals to 66). The condition is older than this branch, but the
wait makes it likelier: a cramped man drinks, takes a step into the open, and loses it (reproduced, 4 -> 3, hp 20). It breaks
"no resources consumed". Add `heal_t == 0` to the condition.

**M3. The benchmark's cases are not what their names say.**
- "against 1" is two Wardens: `vale_lab.gd` `_physics_process` adds the crowd again when `foes.size() <= 1`, which is true of
  a crowd of one. Counted: mean 2.0.
- "nobody" is not the same twice. By night it is the first case, with 66.9 foes of the whole Vale alive; by day it follows a
  crowd and keeps its survivors (mean 0.4, up to 2 near him), because `bench_case` clears foes only when `who != ""`. It is
  also fought at another place. Day and night cannot be compared.
- "against 5" and "against 10" run down to one before anybody new comes. Counted by night: means 3.4 and 7.6; by day 5.1
  and 9.0. Refill as they fall, or print the mean number of foes in the file.
- "effects ms" times only `ImpactStage.draw`. Making the sparks and wounds, `_fx` and `_bits` are not in it, and "no effects"
  only hides `_fx` and `_bits`, so the difference between the two cases is too small.
Frames a second, 99%, worst and "over 16.7" are wall clock per frame and are honest.

## Low
- **L1.** `reeve_sim.gd` `room_near` accepts a place with nothing under it, and `_turning` then (rightly) refuses to go there. He changes
  where he is, with less room than was asked. Reproduced on a ledge 0.35 to 0.43 m wide beside a wall: goal x 0.05, swap at x -0.05
  to 0.01, so the shoulders lack up to 10 cm. His middle stays out of stone and he does not fall. The floor should be part of
  `room_near`, so that he stays a man there.
- **L2.** `werewolf_sim.gd:80,85` waiting at a bell and opening a save call `become` without asking for room. All 7 waking
  places have room; so do all but 1 of the 519 to 607 places round each bell from which it can be rung. Theoretical.
- **L3.** `vale_sound.gd` "cramped" plays `warn_cur`, which is a hound's warning before it bites: a false alarm in a fight.
- **L4.** `werewolf_view.gd:86` the glow that "breathes" while he waits is never seen: the game uses ArtsView, which does not
  come from WerewolfView, and WerewolfSim never sets `cramped`. Dead code; and if it were wired up, a pulse that goes on
  would break "once, not repeated". Remove it.
- **L5.** `project.godot:2` "saves stay where they are" holds on Windows, not on Linux: the old folder there is `godot/`, the
  new one `Godot/`. Both now exist on this machine. No player is on Linux; correct the comment.
- **L6.** `vale_view.gd` `_uncover` asks `stopped_at`, which knows blocks, pillars and posts. Rocks, trees and hills
  never open round him. By reading only; the picture audit has to say whether he is ever lost behind one.
- **L7.** `diagnostico.ps1`: if the folder cannot be written to, the game writes to `user://bench.txt` and the script ends
  without a word, because `$out` is missing. Say where the file is.
- **L8.** `yard_audit.gd` "change" always starts from standing still, and judges a refusal with `room_near` itself, so it cannot
  see a refusal that is wrong. My probes above cover both; worth keeping one of them as a test.

## Interplay after the merge
- Guard: held while cramped it covers him; held through the change the wolf has none; at dawn, with the button still down, it covers again.
- Death while cramped: he wakes at the bell as a man, whole, and the change begins 5 ticks later, with its normal course.
- Ultimate while cramped: works, told once. Rest and wait while cramped: morning, a man, flag cleared.
- Dawn while cramped: nothing happened, nothing is left over. Told at most once a night (60 nights, in and out of a passage, dodging).
- Save while cramped: he comes back at the last bell, as the wolf, with room. `cramped` is not saved and need not be.
- Arts, blows, chain: the change waits for them, as before.
- Hit while the change runs: 12 changes among 4 foes, 162 ticks with a foe striking: no wound, no life lost.
- Foes pushing during the change: never put into stone in the fuzz.
- When there is room, length, ticks of the cracks, swap and howl are untouched by the diff.

## Light and camera (by reading)
No exposure, tonemap or hour value changes; stone and ground are darker (1.3 -> 1.08, 1.25 -> 1.04). `_front` and `_back` light only the
layer of the bodies, and the bodies are not on the layer the contact shadows fall on (run time, one mesh looked at: layers 512, decal
mask 1). Cost a frame here: `_uncover` 56 us, `_ground_them` 28 us; `room_near` 27 us, at most every 12 ticks while cramped.

## Export (by reading, plus `project()` run on the real file)
Both keys are replaced once, `him_at` is kept. That earlier builds were called "Dark Fantasy The Vale" is in no older commit:
the repository cannot prove it. Before shipping, look on the owner's PC for
`%APPDATA%/Godot/app_userdata/Dark Fantasy The Vale/vale_world.json`; if the name is wrong, his save seems lost.

## Not checked
- Any picture: the look of the opening, lights, decals, shaders on a real card, camera distance. No rendering was run here
  (two picture audits were already using the machine). `sight_audit.gd` was read, not run; nor was the full `yard_audit`.
- Windows: the .exe, `diagnostico.ps1`, the .bat files, where the save lands. No PowerShell here. GPU ms reads 0 headless.

## Answers (author, not re-audited)
Fixed: H1 (scripts are timed by the lab itself, the engine's hand-over and the card apart), M1 (told after nightfall's own words), M2 (nightfall waits for the phial; test in wall_test), M3 (road cases first and named so, whoever falls is replaced at once, what the columns hold is written under the table), L3 (a dull knock, not a hound's warning), L4 (removed), L5 (comment), L7 (says so).
Left: L1, L2 (all seven waking places have room), L6 (rocks, trees and hills do not open), L8. The older builds were called "Dark Fantasy The Vale": read in the project file they were exported from.
