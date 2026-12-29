# ADR 0017: Ways into a combo are lines of data

- Status: proposed (architecture, T2); every number and every line is a hypothesis until Keanu plays it
- Asked for by Keanu, 2026-12-28: branched combos after a hit, a dodge, a parry, with the stick, and while changing body, in a
  system that is set up in data "avoiding dozens of rigid conditions spread through the code"

## Context
ADR 0015 lets one art lead into another (`ArtLink`). Everything else, ordinary blows, guard, dodge and the change of body, could only
end and let an art begin from nothing. Each new branch would have been one more `if` in `ArtsSim`.

## Decision
- `game/data/vale/combos.json` holds the ways, one line each: after what, in which ticks, which button, which body, where the stick
  leans, whether the blow must have met someone, what must be learnt, which art follows and at which tick it is entered.
  `ComboWays` (`src/vale/arts/combo_ways.gd`) reads them, finds faults in them, and answers one question: what is open now. The first line that fits wins.
- What follows is always an `Art`. A new blow that ends a string is a `.tres`, a pose and a line, and has walls, damage once per foe, saves and impact
  by itself.
- `ArtsSim._by_a_way` is asked before the old rules. If no line fits, everything is as it was.
- A way never goes round a price: the art must be sharp, paid for in stamina, worn or named, and fits once in a chain.
- Ways open after contact, never before. A blow that met nobody opens later. This is the commitment of a heavy weapon.
- `enters` leaves out part of the wind-up; at least 8 ticks must stay before the art strikes, or the line is a fault.

## Consequences
- The buffer (14 ticks) is the one there was.
- The arts of the skill tree that are ways (Predator's step after a perfect defence, Judgement after a parry, offensive change, memory of the
  flesh) become lines with `needs`, and the poses they lead to.
- Not in it: strings inside an art (still `ArtLink`), the riposte and the shove (still `Guard`), and an art begun during the change itself: the
  approved change holds his hands, so a way opens when it lets go.
- Which passages are fit to be seen is told by `tests/transition_audit.tscn`, not by the data.
