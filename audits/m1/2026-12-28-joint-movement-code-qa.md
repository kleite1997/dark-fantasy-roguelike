# Joint movement version: code audit (T2)

Date: 2026-12-29. Auditor: qa-engineer (did not write the code). Target: `6e47de6`; base for comparisons `82fdd9f`.
**Verdict: pass with fixes.** No crash, no NaN, no lost change in the merge, and drawing the game does not alter the rules.
Fix H1 before anyone trusts the benchmark's list of causes. Fix M1, and decide M2, before merge.

A first auditor was cut off. I reused its probe after reading it. Its "leap" case never leapt (nobody was in the list of those near until one
tick had passed), so I repaired it and ran it again; its first leap numbers are void.

## Findings

### High
**H1. The benchmark blames Windows for the game's own work.** `vale_lab.gd:334-339`: `worked` stops counting before `view.tell()`,
`sound.tell()` and `sound.watch()`, although its comment (line 50) says it holds effects and sound. `bench.gd:219` then reports "nothing the game can
see: driver, Windows or another program". With clocks round those calls (`--fixed-fps 60`, headless):
- road by night, tick 645: **sound 19.2 ms**, view 2.0 ms. The report gave the 39.4 ms stop at second 10.83 (the same moment) to Windows.
- fight without effects: 4 to 11 ms on each tick in which several die, on the same ticks as stops given to Windows.
- those stops fall on the same seconds (1.03, 5.50, 8.18, 10.63, 10.92) in the runs at 60 fps, at 144 fps and with `--warm=no`. Another program would not.

`vale_sound.gd:134` loads each sound from disk the first time it is played, during play. That probably explains the 19 ms, but I did not isolate it.
If so it is a real stop in the game, which preparing the effects does not touch. Fix: count these calls, with a column of their own; prepare the
sounds while loading; word the last cause "not measured".

### Medium
**M1. After a change of body the turn starts from old angles.** `turning.gd:92`, `if clock - _at > 1.5`. Each body has its own clock, put back to 0
at a change (`knights_view.gd:362`), so the difference is negative and the reset does not happen. From the second time a body is worn, its first
steps use the angles of its last walk. Against a run with a clean reset: head 71 degrees off instead of 31 on the first tick, joints up to
0.72 m from where they should be, over about 16 ticks. The rules are not affected. With `absf(clock - _at) > 1.5` the difference is gone (tried, then undone).

**M2. The new leap changes the rules, not only the picture.** `reeve_sim.gd:151-157` lowers the arc from 1.25 to 0.42 m and lands 0.53 m shorter.
Same start with the old and the new numbers, prey behind a low wall:

| Wall | Prey at | old | new |
| --- | --- | --- | --- |
| 0.7 m | 5, 7 m | bites | bites |
| 0.9 m | 0.9, 1.2, 2 m | bites | **stopped, no bite** |
| 1.1 m | all five distances | bites | **stopped, no bite** |
| 1.3 m | 5, 7 m | bites | **stopped, no bite** |

The comment "at them, not over them" suggests it is meant, but no test covers it and I found no note of it in STATE or KNOWN_ISSUES. Also, with
prey 0.9 m away the wolf ends up to 0.69 m further back than it began (0.29 before): the landing place is behind it. Clamp it to where it stands.

**M3. "With and without effects" are two different fights.** `vale_lab.gd:194-207` resets the place and the enemies, not stamina, heat or the tick that
decides when arts are used (`bench.gd:137`). The case with effects began with stamina 30, heat 0, tick 37 of 100; the one without with 100, 1.0 and 14.
The second kills ten at a time every few seconds; the first killed 8 in all. The rules cost 0.67 ms a frame in one and 0.34 in the other, and the
one *without* effects had more stops (5 against 0). The report calls the difference "what they cost the card": it is not. Start both from the same state.

**M4. Three fixes of the last audit have no test that can fail.** Mutations, each run with `--only=anatomy`:

| Mutation | Result |
| --- | --- |
| `--solver=off` | 11 failed: good, this was M2 |
| `wounds()` always false (old M3) | **37 passed, 0 failed** |
| guard against 0/0 removed (old L1) | **37 passed, 0 failed** |
| `Clearance.rest` does nothing (old L3) | **37 passed, 0 failed** |

### Low
- **L1. The script never ends if the game does not start** (by reading; there is no PowerShell here). `diagnostico.ps1:37`: `Start-Process` without
  `-ErrorAction Stop`. If VAELORN.exe is missing or blocked, `$game` is empty and `while (-not $game.HasExited)` loops for ever.
- **L2. "Warm" may be cold after an update.** `diagnostico.ps1:63` warms up only if `quente_*` does not exist; a new build unzipped over the old one skips it.
- **L3. Each "paragens" run leaves two folders** in `pastas_de_teste`. Nothing removes them.
- **L4. One pipeline is enough to take the blame.** `bench.gd:202` names pipelines first whatever the scripts or the card cost in that frame.
- **L5. A stop must be twice the usual frame** (`bench.gd:165`): at a usual 15 ms, one of 29 ms is not listed. It does count in the lows and "over 16.7".

## State of the last audit's findings
- **M1 fixed.** `room_test.gd` uses a fixed depth, 5 cm. Three known exceptions are allowed 11, 11 and 17 cm; measured today earthbreaker 100 mm,
  light 97 mm, wolf light 152 mm. The hands are still that far inside him beside a wall: the test holds the fault, it does not cure it.
- **M2 fixed** for the 11 moves in `HELD`; other moves are only checked for being listed.
- **M3, L1, L3 fixed in the code** (`hero_reeve.gd:378`, `clearance.gd:176`, `clearance.gd:247`), untested: see M4.

## Checked and sound
- **Rules.** 4,000 ticks with arts, 80 hits, 4 changes of body and 3 leaps: the same state on every tick with no view, a view each tick, and one every
  third tick. 0 parts not finite.
- **Frame rate.** The worst joint at 2 and 4 ticks a frame against 1 is no regression:

| | man 2 | man 4 | wolf 2 | wolf 4 |
| --- | --- | --- | --- | --- |
| 82fdd9f, worst / mean m | 1.40 / 0.092 | 1.03 / 0.099 | 1.15 / 0.176 | 1.82 / 0.208 |
| 6e47de6, worst / mean m | 1.13 / 0.080 | 1.04 / 0.133 | 0.99 / 0.143 | 1.45 / 0.207 |

- **Teleport.** Under 3 m the man's feet trail behind him (moved 2.5 m: 1.43 m after 16 ticks). The base was worse (2.13 m). Over 3 m they are reset.
- **Averages, lows and percentiles.** Worked out again from `f60.frames.csv`, they match. In a 10 s case the 0.1% low is one frame; use 60 s.
- **The same run each time.** The end marks of all five cases are equal at 30, 60 and 144 fps and without preparation.
- **Player's files (by reading).** APPDATA is changed only while the game starts and is put back in `finally`; the script deletes nothing; the path in `--bench` is
  quoted; with `--bench` the game neither reads nor writes the world (`vale_lab.gd:88`).
- **Merge.** Of the nine merges since `c25c0db`, eight are clean. `6e47de6` had one conflict (`guard_parry`): it took the new parry and kept `gl` from the other side.

## What was run
Godot 4.7.2 headless, 4 slow cores: the mutations above; `--only=room,guard` 108 passed, 0 failed; the probe's `drawn` and repaired `leap` here, `rate` and `jump`
on a copy of the base; the quick benchmark twice with clocks added. All source changes were undone.
From the first auditor, not run again: the probe's `rules`, `rate` and `jump` on `6e47de6`, and the benchmark at 30, 60, 144 and `--warm=no`.

## Not checked
The whole suite and the collision audits (run elsewhere). Anything with a real card: pipelines, GPU, video memory, cold and warm, so **whether preparing the effects cured the
stops on the road is still open**. The script on Windows. The look of any of it. A pause while turning (read only: no tick, no change). `--true-iron`.

## Answers of the author (99dad62, not audited again)
- **H1 fixed.** All 75 sounds are read while the place loads (`ValeSound._fetch`), except with `--warm=no`.
- **M1 fixed.** `Turning` forgets a turn older than 1.5 ticks; test in `wall_test.gd`.
- **M2 kept.** It follows from the approved low leap: 9 of 1200 leaps on the real map are stopped, 2 before. KI-015, a test holds the walls it clears, and the landing behind the prey is clamped.
- **M3 fixed.** The case with and the case without effects end with the same mark.
- **M4 fixed** (2026-12-29, by the bodies thread, not re-audited). `anatomy_test.gd` `_corners` and `_cuts`: each of the three mutations above now fails one test.
- Low: the missing exe and the warm folder of another build are handled. Open: two folders in each "paragens" run, a stop blamed on a single pipeline, stops under twice the usual time not listed.
