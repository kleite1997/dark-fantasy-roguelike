# 0016: The man's guard, perfect parry and answers

Date: 2026-12-28. Status: accepted for testing (Keanu chose a parry with the pole; numbers are provisional).

## Decision
- One button (Left Ctrl or a mouse side button). Held it blocks; a blow that lands within `window` ticks of the press is parried. The
  perfect dodge is unchanged and wins if both would apply. The wolf has no guard.
- Every enemy blow names a `category` in `data/vale/rules.json`; `player.guard.categories` says what a guard is worth against it.
  Code never asks which enemy it is.

| Category | Held | In time | Sign over the enemy |
| --- | --- | --- | --- |
| parryable | stops it, costs breath by force | thrown open | pale star, turning |
| blockable | the same | costs little, no opening | grey star, still |
| crushing | costs 1.7 times, a quarter gets through | costs little, no opening | wide, amber |
| grab | nothing | nothing | large, violet (no enemy has one yet) |
| area, evade | nothing | nothing | tall, red |

- Window 10 ticks (167 ms). There is no grace after contact: the delay of screen and hand (assumed 50 to 80 ms, not measured) is inside the window.
  A second press within 40 ticks only blocks, so drumming does not parry.
- Two answers with the light button: `riposte` after a parry (points, one enemy), `shove` after a block (butt, pushes).
- Without breath the guard breaks: 64 ticks with nothing he can do unless another wound throws him out of it, 0.6 of the damage.
- A blow struck while the button is held is struck; a press after a blow began gives its wind-up up.
- `Guard` (`src/vale/defence/guard.gd`) holds the rules, `GuardPoses` the body. `ValeSim._meets` is the only door: a blow asks there before it hurts.

## Why
A separate small object keeps `ArtsSim` from growing and lets combos ask one place whether he is free (`lets_go`).

## Consequences
New enemies must give each blow a category or `GuardTest` fails. Ground blows (`slam`) must be `area`.
