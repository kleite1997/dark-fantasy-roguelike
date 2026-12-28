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

There must be **one** system in the game for this, and the knights thread builds it. The scripts below are a laboratory in
`prototypes/movement_lab/`: use them to measure; do not import them.

## Order of work

1. **Measure** (below). Find the worst tick, which limb, and whether it is wind-up, contact or recovery.
2. **Ask whether the pose is possible.** If the hand is where no elbow can follow without crossing the chest, move the key in
   `art_poses.gd`. A solver cannot save it. In the trial this was our reading of eight blows.
3. **Then the solver**, in this order: collar, right hand, weapon, left hand, elbows. An arm corrected *after* it was solved lets go of the pole
   (12 cm in the trial; 4 cm or less when arm length was asked in the same step).
4. **Measure again, the whole move**, not only the tick that was mended. Mending one crossing often makes another.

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

They are outside edges. A pose rarely touches them. Wrist and forearm turn are **not measured yet**.

Touching is not a fault: the first 2 cm are ignored (cloth, padding). The approved transformation (`turn`, `wake`, `rise`, `fold`) is not touched.

## Prove it

```
L=prototypes/movement_lab
$L/run.sh game anatomy_audit.gd --only=riposte             # what is inside, how deep, when
$L/run.sh game arms_compare.gd --who=man --only=riposte    # today and trial, same ticks
$L/all.sh game /tmp/arms                                   # everything, about a minute
$L/film.sh game parry /tmp/films --bare --eyes=side,front,back --far=3.6 --show   # rods: green outside, red inside
```

A blow passes when **all** hold, each compared with the same blow today:

- at least 80% fewer limb-ticks deeper than 2 cm, and nothing deeper than 4 cm while it cuts;
- both hands within 1 cm of the pole when the pose says they hold it;
- the blade within 6 cm of its drawn path while it cuts;
- no elbow faster than 1.25 times today's peak;
- Keanu has seen the film at normal and slow speed.

These limits are ours, not a standard. If a blow fails one, keep today's version of that blow. Reference results at c9aa390: Guard Piercer passes (34 to 6
limb-ticks); the riposte does **not** (10 cm deep while cutting becomes 20), although its total falls from 63 to 13. A total alone hides that.

Volumes are ovals fitted by eye to the bare bodies (`volumes.gd`): 1 to 2 cm is noise. When a body's shape changes, fit them again.
