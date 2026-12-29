# QA: the dead take turns, lid bearer, mourner (T2)

- Date: 2026-12-29. Commit `325fc7c`, compared with `dcf6f6b`. Auditor: independent, wrote none of this code.
- **Verdict: PASS WITH FIXES.** 0 critical, 1 high, 6 medium, 7 low. Fix H1 and M1 to M4 before Keanu plays.
- "Probe": reproduced by a throwaway script. "Reading": not run.

## High
**H1. Without `minds`, the mourner's nail is a script error.** `vale_sim.gd:900` calls `minds.throws` with no null check. The mourner stands in the graves and the tower with or without the block, so `--old-minds` breaks there.
Probe: `sim.minds = null`, one mourner at 9 m: "Nonexistent function 'throws' in base 'Nil'" as she lets go. No nail flies.
Fix: without minds, leave blows with `throw` out in `_choose`, or always keep a `FoeMind` for the nails.

## Medium
**M1. The Warden's follow-up ignores the turns.** `vale_sim.gd:916` begins the `then` blow straight from "recover"; `may` and `choice` are never asked. The Warden is not the exempt boss.
Probe (6 seeds of 30 s, man still): "return cut" began within 18 ticks of another's blow 3 times in the keep group, 1 with husks, 3 in the tower group. Aimed landings under 14 ticks: 6, 5 and 6. Real contacts 13 ticks apart were seen twice.
Fix: skip the follow-up while `breath > 0` or `_together`, or write the exemption into the ADR.

**M2. The mourner's sleeve ignores `breath` and the limit of two attackers.** `foe_mind.gd:89` returns before both checks for anyone with `keeps`, whichever blow follows.
Probe: sleeve begun 4 ticks after a Bearer's gravestone, with `breath` still running. In another, three melee blows were under way at once.
Fix: decide by the blow, in `choice`: drop blows without `throw` when `breath > 0` or turns are full.

**M3. A cornered mourner never does anything.** The nail needs more than 7.65 m (`vale_sim.gd:945`: over 0.45 of `from`), the sleeve less than 2.3 m. Between them she only backs away.
Probe: walls behind and beside her, man standing at 2.8, 4.0, 5.5 or 7.0 m: 0 blows in 60 s each.
Fix: let her throw from nearer when she cannot retreat, or once `wait` is below `-patience`.

**M4. "Nobody waits longer than `patience`" holds only for hounds.** `patience` is read only for `flanks` (`foe_mind.gd:93`); nothing puts the longest waiting first.
Probe, 8 husks, 6 seeds of 40 s, man still: 5 of 48 never struck (1 of 48 without minds). None starved in groups of 4 or 6.
The test hides it: "all eight get their turn" printed 7 and passes at `>= 7` (`minds_test.gd`, `_turns`).
Fix: when a turn is free, give it to the lowest `wait`; make the test ask for 8.

**M5. The state hash misses almost all the new state.** `state_string` (`foe_mind.gd:254`) has `breath`, the number of nails and the sum of their x and z.
Probe: changing `cowed`, `menace`, `startled` or `parried` leaves the hash equal, and so does a nail with another place of equal x+z, height, way and `back`. (`state`, `wait` and `side` were missing before this commit too.) A replay check notices such drift only once positions change.
Fix: add these fields for each foe, and for each nail `pos`, `vel`, `back`, `t`.

**M6. A Warden's fall frightens nobody.** The ADR and the commit promise it. `minds.broken` is called only from `_to(.., "broken")`; `_slay` (`vale_sim.gd:997`) calls nothing.
Probe: Warden killed outright, husk 5 m off: `cowed` 0. Warden's stance broken: 45.
Fix: call it from `_slay` for a Warden.

## Low
- **L1. Everyone near freezes during a skewer.** `_carry` and `_twist` set "broken" on every tick (`werewolf_sim.gd`), so the fright starts again each time and `startled` never runs out. Probe: a bystander stood still for 39 ticks instead of 14. Fix: call `minds.broken` only when the state was not "broken" already.
- **L2. The shield looks at where the man stands, not where the blow comes from** (`foe_mind.gd:191`). Probe: a returned nail in the lid's back, man in front: 5 damage; lid turned to the nail: 34. Bursts use the same test (reading).
- **L3. `breath` and `_busy` survive `_fill`** (`vale_sim.gd:213` clears only `thrown`). Probe: 30 before a rest or a load, 30 after, so the hash differs from a fresh load; equal 300 ticks later. Fix: a `forget()` in `FoeMind`.
- **L4. The throw through the lid counts as shielded** on its first hit: 157 damage in all against 164 from behind. It still snares, breaks and slams.
- **L5. Ultimates lose about nine tenths of their damage to the lid from the front.** Hunter's Requiem 55 against 568, Last Sin 82 against 922; both break its stance. Abyssal Fury and Predator's Rend, front only: 8 of 50, 6 of 40. Keanu's choice.
- **L6. A blocked nail makes the far mourner the guard's `foe`** (`guard.gd:155`), so the shove that follows would turn to her and not to someone near (reading).
- **L7. The lid sounds like a husk when hit**: it is not in `ValeSound.IRON` (reading).

## Held up
- **Turns among husks, hounds, bearers and lids:** no blow begun under 18 ticks or aimed under 14 apart (husk and mixed groups, still and with the bot).
- **Existing dead:** all five entries and `fight` in `rules.json` are identical. With `minds = null` and only old kinds, 4 fights of 3000 ticks (day, night, Warden, one with the Sexton) gave the same hash as `dcf6f6b`, over every foe and event.
- **Determinism:** 4 bot fights of 1500 ticks, run twice, with every new field and nail in my own hash: equal.
- **Saves:** one written by `dcf6f6b` opens; embers, slain Warden and bell kept, new foes in place, no nail in the air.
- **Nail:** 120 throws at walls 0.1 to 0.6 m thick, none through; 0.217 m a tick. Its way never changes. No damage while invulnerable, changing body or dead. Thrower dead in flight: it still wounds, can be parried, no error. Rest and waking clear it. It flies over a 1 m block.
- **Shield:** back and own recovery open; Guard Piercer, Bonebreaker, Judgement and Silent Execution do the same from front and back; heavy blows shake it fully, man and wolf.
- **View, HUD, sound, bot:** `vale.tscn` headless with both new kinds, day (2400 frames, with a Warden) and night with arts: no script error. By search, the remaining tables keyed by kind have the new kinds or a default.
- **Cost, 20 foes:** whole tick median 1.05 ms with minds, 1.00 without (other mix of foes); `FoeMind.tick` alone 0.025 ms. The machine was busy.

## What was run
Godot 4.7.2 headless, `res://tests/run_tests.tscn -- --only=`
- `minds`: 35 passed, 0 failed
- `vale,guard`: 89 passed, 0 failed

Probes were in `/tmp/qa`, outside the project. Run with `--script`, they print compile errors about the `TimeService` autoload; the probes ran all the same.

## What was not run
The other suites, `check_poc.py`, replays (running elsewhere); `minds_audit.gd`; anything rendered, so looks, glints and sound are not judged; the Sexton with minds on; fights on the real map's slopes and in its keep; melee foes waiting behind walls, out of reach or at the edge of their leash; a game with the `minds` block deleted from the file (only `minds = null`); balance.

## Answers from the author (same day, not re-audited)
- Fixed, with a test each: H1, M1 (the Warden's second blow waits up to 14 ticks for its moment), M3, M4 (whoever waited longest goes next; the test now asks for all eight), M5, M6.
- Fixed, no test of their own: M2, L1, L2 (the nail sent back), L3, L6.
- L4: the lid is now too heavy to be hauled (mass 2.2), so one throw no longer kills it from the front.
- L5: decided that ultimates go through the lid. Provisional, Keanu may choose otherwise. The wolf's light blows still do not.
- Left: L7 (the lid sounds like a husk when hit from behind; its shield has its own sound).
- `minds_audit.gd`, 10 seeds, after the fixes: melee blows on him within 12 ticks of each other went from up to 17.9% to 0% in all eight cases.
