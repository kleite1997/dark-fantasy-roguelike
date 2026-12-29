# 0020: The dead take turns, and two new ones join them

Date: 2026-12-29. Status: built, waiting for Keanu to play it.

## Context
Combat brief, step 8: legible attacks, group behaviour and a limit on simultaneous attackers without the rest
standing passive; reactions to the parry, to a broken guard and to the change; no difficulty through more life or damage.
Keanu likes the existing dead, so their life, damage, blows and looks stay as they were.

## Decision
- `FoeMind` (`game/src/vale/foe_mind.gd`) decides only what the dead do *between* blows. Numbers live in the `minds`
  block of `game/data/vale/rules.json`. Without that block the simulation behaves as before (`--old-minds`).
- Two blows never begin within 18 ticks, nor are aimed to land within 14 ticks of each other. The Sexton is exempt.
- Those who wait keep a ring, spread round him, threaten with a gesture that hurts nobody, and take an opening he leaves.
  Whoever has waited longer than `patience` goes next.
- A parry, a broken guard, a Warden's fall and the change into the wolf each make those who see it hesitate.
- Two new dead: the **lid bearer** (shield: `lid`) turns blows from the front, at a cost to its poise, and is
  opened by heavy blows, four named arts, the ultimates, a parry, or going round it. The **mourner** (`mourner`) keeps its distance and throws
  one coffin nail at a time, which a guard stops, a perfect parry sends back, and a wall blocks.
- They replace husks in three places (graves, keep, tower); the number of dead in each place is unchanged.

## Consequences
- Fights with several dead are more readable and last a little longer. Measured by `tests/minds_audit.gd` with a bot, never a person.
- The rules are data; every number is provisional until Keanu has played.
- Replays recorded before this change no longer play the same in the Vale.
