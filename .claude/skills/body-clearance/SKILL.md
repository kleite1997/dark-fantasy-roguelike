---
name: body-clearance
description: >
  Keeps arms, hands and the pole out of the body's own trunk, head and thighs, inside human or animal joint limits, and proves it on
  every tick. Use when an elbow, hand or shaft passes through the chest, a joint bends too far, a hand leaves the pole, before a new
  blow or pose is shown, or when writing or changing an arm solver. Covers the Hunter's and the Wolf's separate limits. Not for bodies
  or weapons in walls (`walls-and-camera`), feet and gaits (`walk-and-skeleton`) or drawing the blow (`combat-bodies`).
---

# A body that does not pass through itself

Never hide a crossing with cloth, light, effects or the camera (Keanu's rule). Measure bare, from side, front and back.

The game has **one** system for this, and only one: `game/src/vale/heroes/anatomy.gd` (the volumes of each body, joint limits, and the
list `admits` of what the solver may touch) and `clearance.gd` (moves hands and turns elbows, looking a few ticks ahead). Do not write a
second. Keanu's rule: it is never switched on for everything; a movement is let in alone, when it is better with it than without.

## Order of work

1. **Measure**: `anatomy_audit.tscn` (below). Find the worst tick, which limb, and whether it is wind-up, contact or recovery.
2. **Ask whether the pose is possible.** If no elbow can reach that hand without crossing the chest, move the key. A solver cannot save it.
   How to draw keys: `combat-bodies`.
3. **Then the solver**: compare `--solver=off`, as it is, and `--solver=all`. Put the movement in `admits` only if the middle one wins.
4. **Measure again, the whole move**, also cut off by a dash and by standing still. Mending one crossing often makes another.

## What was learnt

- With hand and shoulder fixed, an elbow has one freedom: the angle round the line between them (the swivel angle; Tolani, Goswami and Badler, 2000).
- **Correcting on the tick comes too late** and can drag the elbow through the ribs to the other side. A blow is made of keys, so its future is known: price
  25 angles on every tick (depth inside, distance from the drawn pose, turning since the last tick) and take the cheapest path through the blow.
- The shoulder needs a **collar**: up to 4.8 cm up and 4.5 cm forward for the Hunter, 6 and 7 for the Wolf. These are our guesses, not published figures.
- While the iron cuts, a hand may move only 5.5 cm. Outside the cut, 20.
- Making a plan takes about half a second: make it at build time and store it.
- First ticks of a blow are often the worst: guard and first pose are mixed in a straight line. Look there first.

## Limits

| | Hunter (published norms for people, AAOS) | Wolf |
| --- | --- | --- |
| Elbow | 0 to 140-150°, never locked straight | same solver, odd angles cost less |
| Shoulder | forward 180°, back 40-60°, out 160-180° | blade slides further on the ribs; no figure found |
| Wrist | bends 60-80°, back 60-70°, sideways 20 and 30° | not checked |
| Trunk | forward 90°, back 30°, sideways 30°, turn 30° | bends in the loins |
| On all fours | does not apply | fore legs carry weight: leave them out of the arm solver |

They are outside edges. A pose rarely touches them.

Touching is not a fault: the first 2 cm are ignored (cloth, padding). The approved transformation (`turn`, `wake`, `rise`, `fold`) is not touched.

## Prove it

```
godot --headless --path game res://tests/anatomy_audit.tscn -- --who=man --only=riposte [--solver=off|all]
xvfb-run -a godot --path game --rendering-method forward_plus --fixed-fps 60 res://tests/body_film.tscn -- --who=wolf --out=/abs/dir --play=leap:31 --anatomy
```

A blow passes when **all** hold, each compared with the same blow today:

- at least 80% fewer limb-ticks deeper than 2 cm, and nothing deeper than 4 cm while it cuts;
- both hands within 1 cm of the pole when the pose says they hold it;
- the blade within 6 cm of its drawn path while it cuts;
- no elbow faster than 1.25 times today's peak;
- Keanu has seen the film at normal and slow speed.

These limits are ours, not a standard. If a blow fails one, keep today's version of that blow. A total alone hides things: in the trial the riposte
fell from 63 limb-ticks to 13 while its worst crossing, during the cut, went from 10 cm to 20.

Volumes are fitted by eye to the bare bodies: 1 to 2 cm is noise. When a body's shape changes, fit them again. The trials that came before the
game's system are in `prototypes/movement_lab/`; do not import them.
