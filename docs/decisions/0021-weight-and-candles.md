# 0021: Rushes instead of turns; the lid has weight, the candles go out

Date: 2026-12-29. Status: built, waiting for Keanu to play it. Extends 0020.

## Context
Keanu approved the look of the two new dead and the coordinated fighting, and asked for more: the group must not look like a
queue; the lid must be a heavy object and not a plate without mass; the mourner must be deliberate, ritual and readable.

## Decision
- **Roles** (`FoeCircle`): press, flank, guard, roam, far. Each has a place round him that is not in stone. Who has struck gets away.
- **Rushes**: one to three blows close behind each other, then a lull of 8 to 44 ticks. Never two within 14 ticks of landing, a nail in
  flight included. One greedy enemy may break in when he leaves himself open, once in 200 ticks at most.
- **The lid** (`FoeWays`): what it stops wears it in two steps (130, 300), and each lets more through (15, 27, 42 %). It covers 130 degrees when he stands
  firm and 80 when he has lost his footing. A heavy blow knocks it aside for 26 ticks. He sets it down before a blow, and then hardly turns.
- **The candles**: hurt, the mourner loses the nail she was heating and cannot throw for 170 ticks. Pressed, she goes behind somebody.
  Her throw is told for 74 ticks instead of 56.
- **Drawn apart from the rules** (`FoeRig`): springs for lid, head, hands and sleeves. It never changes a position the rules use.

## Consequences
- Both are easier to answer than before; nobody has more life or damage. The bot's numbers are not a person's.
- Their meaning in the story is open: the Narrative Bible is not in the repository.
- Replays recorded before this no longer play the same in the Vale.

## Corrections after the independent audit (same day, 92c4e9b and 62075b7)
Report: `audits/m1/2026-12-29-weight-and-candles-code-qa.md`. What this record first claimed and the code did not do:
- **The opening** only counted while he drank. It now counts after a heavy blow or an art too. Bot fights show no clear rise in
  difficulty (48 fights, no deaths; short and noisy).
- **"Never two within 14 ticks"** holds between blows at arm's length. A nail can still land with one: 1 of 77 in the audit.
- **"A place not in stone"** is a preference: 3.9 % of the sampled places did not fit a body.
- **Night** (b5c72b1): the first try (3fbecca) made the dead harder to see. Now a stronger cold edge, and a warm one before a blow:
  outline parted from the background 82.7 to 86.9 %, picture light 26.6 to 26.7. He himself is unchanged.
- **Walls** (`FoePath`): with stone between, they walk round to the door instead of along the wall. Costs at most about 1.2 ms in the
  tick that first sees an area, 0.16 ms later (cloud machine, script side).
- **Still open** from the audit: a nail that missed holds others back for a while; a second mourner gets no place of her own; the
  worst tick with ten foes is about 1.9 ms, above the 1 ms the profiling skill asks for.
