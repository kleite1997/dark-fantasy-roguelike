# Damage follows the iron

Status: accepted (Keanu, 2026-12-28: option C for normal blows, Headsman's Reap and Iron Verdict).

- A blow counts only where the drawn weapon passes the target. What the weapon reaches is measured off the drawn body
  (`tests/iron_measure.gd` writes `data/vale/iron.json`): measure again whenever a pose changes.
- The step may grow by up to 15 %, only as much as the target needs. Out of reach it stays an ordinary step.
- Aim help turns him 20 degrees at most and only towards somebody within 35 degrees of where he faces.
- The heavy blow wounds each target on the tick the iron passes it, not all at once.
- Cost, a balance matter: Headsman's Reap reaches about 2.5 m plus its step, where 3.8 m used to count.
- `--as-before` restores the older counting for comparison. Not decided here: the wolf's ground crack, which is the ground
  and not the iron, and the heavy blow's back half, which passes behind him and wounds nobody.
