# Code QA: The Last Sin on trial, combos, morsels, art damage (T2)

- Date 2026-12-29. Commit `00d3e71`, diff against `8609783`, limited to the four parts asked for. Independent auditor; no product code changed.
- **Verdict: pass with fixes.** Without `--sin` nothing found that is wrong with the Last Sin. H1 should be fixed before Keanu tries ways c and d; M1 to M4 before any of them goes into the game.
- Line numbers are in `game/src/vale/`.

## What was run

All with `timeout -s KILL`, headless, Godot 4.7.2, from `game/`.

| Command (`res://tests/...`) | Result |
| --- | --- |
| `run_tests.tscn -- --only=vigil,ultimate` | 164 passed, 0 failed |
| `--only=arts,combo,called,curse,wild` | 345 passed, 0 failed |
| `--only=impact,guard,page,room` | 206 passed, 0 failed |
| `--only=anatomy` | 59 passed, 0 failed |
| `zz_vigil.tscn` (rules: interruption, death, rest, change, budget, same seed) | findings H1, M1, M2, L1, L2, L3 |
| `zz_view.tscn` (Vestiges, morsels, sounds; dummy renderer) | findings H1, M3, L1 |
| `zz_keyed.tscn` (60 381 ways into a blow, both bodies) | 0 values not finite |
| `zz_real.tscn` (82 samples of the man's real ways; the Dance played through rules and view) | finding M4 |
| `zz_same.tscn` on `e152230` and on `1e1bdda` | identical hashes |

The probes are left in `game/tests/zz_*`; they print, they assert nothing.

## Findings

### High

**H1. Vestiges of a broken-off Last Sin stay for ever, and strike in the next one, wherever that is.** `arts/arts_sim.gd:212-222`, `arts/vigil.gd:58-62`.
The first two strokes of c and d leave marks before the vigil opens (c: ticks 32 and 36, vigil at 48; d: 62 and 66, vigil at 79). If he leaves in between, `left` is still 0, so `Vigil.tick` never reaches `end`, and `begin` does not clear either.
- Reproduce: `zz_vigil`, lines `STALE`. c: dodge on tick 46 or 47, or a blow of 40 on 33, 45 or 47. d: dodge on 77 or 78, or a blow of 40 on 63, 76 or 78. Each leaves 1 or 2 marks, gauge 0, no vigil.
- Then used again 20 m away: the old ones strike at the old place too, and a foe standing there lost 46 or 115.
- In the view (`zz_view`, `VIEW dash46`) both are still drawn 14 s later.
- Dying in the same window is clean (0 marks).
- Fix: end the vigil when it is not open, there are marks, and he is no longer in an art with `vigil > 0`. Also decide whether a dodge in those two ticks should cost the gauge and give no vigil: `dodges` (46, 77) is 2 ticks before `vigil` (48, 79).

### Medium

**M1. The damage budget does not hold.** `arts/vigil.gd:102-105`.
The budget is charged `damage * broken_bonus`, but `_strike` below it also applies critical hits (4 %, x1.8), `stats.damage`, the pact and Executioner. Twelve foes, five Vestiges, 40 seeds, budget 420:

| Critical | Damage bonus | Worst total | Seeds over 420 |
| --- | --- | --- | --- |
| as it is (4 %) | none | 494 | 15 of 40 |
| +10 % (Crow's Eye) | none | 572 | 29 of 40 |
| as it is | +35 % | 666 | 40 of 40 |
| +10 % | +35 % | 772 | 40 of 40 |

`vigil_test.gd` checks a single seed, which stays under. Fix: charge what was really done, or say in `rules.json` that the budget is before bonuses.

**M2. Vestiges already released are not ended by anything.** `arts/vigil.gd:32-36`: `end` clears `marks`, not `again`; `_fill` (`arts_sim.gd`) does not touch the vigil.
Released, then he dies: 4 Vestiges still strike, the foe loses 207 while `phase` is `dead`. The same after becoming a man (207) and after a stun (207; that may be wanted). At a bell they still go off, with their events, in phase `rest`. Fix: `end` clears `again` and the budget on death, and `_fill` calls it.

**M3. A Vestige cut short by the end of the vigil is never let go, and flashes up in the next one.** `arts/vestiges.gd:90-96, 121, 178`, `arts/arts_view.gd` `_leave_wake`.
A trace needs 9 more ticks after its stroke; they are taken only while the vigil is open or an ultimate runs. If the vigil ends sooner, the trace waits (`late=6` after 10 s, and in the real view after 14 s). In the next ultimate it is completed with the new place: visible for 30 ticks, with a band 55.9 m long when that is 50 m away. Bounded (7 traces reused), so not a growing leak. Fix: on `vigil_over`, free every trace with `late > 0`.

**M4. The same blow twice in a row starts from the stale pose of the first time.** `heroes/hero_pierced.gd:403`, `heroes/wolf_rig.gd:102`: `_take_up` runs only when `move != _doing`.
Real play reaches it: Dance of Blades, then light four times gives `dance_thrust` after `dance_thrust` (ticks 50, 75, 100 in `zz_real`). `_joined` still starts at hand (0.44, 1.20, 0.46), from the first entry, while he is shown at (0.16, 1.39, 0.95). `Passage` hides the jump, so there is no snap, but the wind-up goes by a place he is not in, which is what `take_up` was written to avoid. Only the picture; the rules are not touched. Fix: also take up when `t` has gone back.

### Low

- **L1. A vigil lives through rest and travel at night.** `_fill` and `_stand_at` do not end it. Forced in `zz_view` at night: rested, moved 40 m, last stroke struck at two marks 40 m behind. By day he turns into a man and it ends. In play it needs nobody hunting within 24 m and a bell within 4.5 s.
- **L2. `state_string` does not know the vigil** (`arts_sim.gd`, last function). Two equal runs gave equal strings, but a replay check could not see marks, budget or `again` drift apart until damage differs.
- **L3. A wrong letter (`--sin=z`) silently gives the Last Rite** instead of the Last Sin (`arts_sim.gd` `_worn` gets null). Easy to mistake for the thing on trial. Warn and fall back to `""`.
- **L4. Comments promise more than the code does:** "no hand is thrown across him to be in time", yet `keyed.gd` caps the time at one tick before the blow, and the hand reaches 0.18 m a tick from `predators_step` into `dance_of_blades` (HASTE says 0.115 "on the whole").
- **L5. Missing tests:** interruption between first stroke and vigil, death after release, budget over many seeds, the same move twice.

## Checked and found right

- **Without the flag:** `ArtsSim` with the bot, last sin worn, an ultimate asked for every 400 ticks, 3 seeds, 5000 ticks each: state and events hash the same before (`e152230`) and after (`1e1bdda`) the commit that brought the trial. 5 or 6 Last Sins began in each run. The three bot paths gave the same run, so this is 3 cases and not 9. Later differences in `last_sin.tres` (push 4 to 5, lift 5) come from the ultimates commit, not from the trial.
- **Vestiges:** the suite's cases for wrong side, behind, beyond, 2.5 m higher and behind a wall pass. The wall check is the one all his blows use. No more than 5 marks. Foe ids are never reused, so `_took` cannot confuse two.
- **Save and load:** by reading, `keep` does not write the vigil and loading makes a new `ArtsSim`; it is simply gone. **Pause:** by reading, neither `step` nor `tell` runs.
- **Change of body, end of time, death in the open vigil:** all end with no marks.
- **Same seed, same result:** state strings equal over a full play of d.
- **Combos:** 39 861 (man) and 20 520 (wolf) entries, also on the blow's tick, after it and after the end: nothing not finite, nothing left after `begin_fresh`, all end as drawn. On the 82 real samples the pole is at most 6 degrees and the hand 0.00 m (rounded; hand read on the eight worst) from the drawn stroke while the iron counts. `combos.json` is unchanged in this diff.
- **Morsels:** gone 40 ticks after being let go, start again cleanly, all transforms finite over 500 ticks. All `heard` ticks are within their art, all sounds exist, `watch` runs once per tick of the rules, not during hit stop.
- **Damage:** 23 arts raised, by x1.24 to x1.63. Bonebreaker 40 at `8609783`, 75 in `e152230`, 55 now. `hunters_requiem`, `soul_devourer` and `last_sin` have exactly the damage they had.

## Not checked

- Nothing was rendered: how Vestiges, morsels and shaders look, and how sounds sound, is unjudged. No frame times were measured.
- Whether the raised damage is good balance. The full suite, `check_poc.py` and replays were not run.
- Save, load and pause mid-vigil were read, not played. Walls: only the suite's case, no corners or slopes for Vestiges.
- The wolf's real ways were not measured one by one, only the general sweep for values not finite.
- Clearance of poses beyond what the anatomy suite covers.
