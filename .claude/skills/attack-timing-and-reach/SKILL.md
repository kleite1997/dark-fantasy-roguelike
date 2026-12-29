---
name: attack-timing-and-reach
description: >
  Reads and tunes when a blow starts, lands and lets go, and how its step adapts to the distance of the foe. Use for frame data,
  parry and dodge windows, cancels, buffering, a thrust that passes through or falls short, an attack that should track or lunge, or
  comparing light, heavy and special. Not for the shape of the pose (`combat-bodies`), effects and hit stop (`game-feel`) or walls
  (`walls-and-camera`).
---

# When it lands, and where

The rules decide time, place and who is hit. The body is drawn round them. Hit areas never follow the bones; a test compares the two.

## Read a blow

One tick is 1/60 s. Write both: "tick 16 (267 ms)". Read them from the data (`game/data/vale/arts/*.tres`, the rules in `reeve_sim.gd`), never off a film.

| | First contact | Cuts for | Whole move | Free |
| --- | --- | --- | --- | --- |
| Light cut | 6 | 1 | 24 | 15 |
| Heavy cut | 25 | 1 | 51 | 40 |
| Guard Piercer | 16 | 3 | 44 | 32 |
| Headsman's Reap | 21 | 11 | 62 | 46 |
| Iron Verdict | 35 | 2 | 84 | 66 |
| Earthbreaker | 50 | 2 | 96 | 80 |

(Commit c9aa390; the four arts read again at c9de90c, unchanged. Read again before quoting.)

- **Weight is told by time**, before and after, more than by effects. If a heavy blow does not feel heavy, look at the wait and the way back first.
- **A window is a promise.** The parry is 10 ticks (167 ms), with no wind-up; a second press within 40 ticks only blocks. Keanu asked for 120 to 180 ms.
- **Enemy blows** should give the player time to see and answer: flag first contact under 340 ms (one author's rule, not a law).
- **Cancels** open after the price is paid, never before contact. **Buffer** a press made just before a window opens.
- Player figures for other games are Community at best: see `behavioral-game-analysis`.

## Fit the step to the distance

The idea is motion warping (Epic's documentation describes theirs): a window inside the move in which the ground covered is scaled so the iron arrives on the tick of contact.

1. Measure how far the iron reaches from the body on the contact tick, and how far the move walks until then.
2. Want: distance to the near side of the foe, plus how deep the points should go (0.25 m in the trial).
3. Scale only the steps **before** contact: `(want - reach) / drawn step`, held between 0.45 and 1.35. Beyond that the feet stop matching the ground.
4. Keep the game's smallest gap: never walk into the foe.
5. Send the scaled step through the function that stops at walls. **Collision has the last word.**
6. Turn towards the foe before the blow commits, never while it cuts.

A longer lunge is a change of **balance**: try it switched off, and ask. Keanu decided it for the Guard Piercer on 2026-12-28: the step fits the distance by at most 15%, reach stays about 4.6 m, and it hurts only where the iron touches. No pull towards the foe, no teleport, no stretched arms.

## Prove it

```
L=prototypes/movement_lab
$L/run.sh game trials_compare.gd --only=thrust     # ground covered and points past the foe, 1.4 to 5.4 m
godot --headless --path game res://tests/run_tests.tscn -- --only=arts
```

Reference (c9aa390): today the points go 1.08 m into a foe up to 3.2 m away and miss at 4.4 m. In the trial they go in 0.25 m from 3.2 to 4.4 m and miss at 5.4 m.

Passes when: points 15 to 35 cm inside across the intended range; contact on the same tick as before; no foot slides more than before; walls still stop
him; the existing tests stay green; and distances outside the range fail honestly, with a miss and not a teleport.
