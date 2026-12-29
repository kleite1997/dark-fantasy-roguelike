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
