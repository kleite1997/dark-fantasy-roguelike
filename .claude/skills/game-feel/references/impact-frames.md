# Impact frames in the Vale: what worked

Read before changing `heroes/hit_impact.gd`, `assets/shaders/vale_impact.gdshader`, a hold, a shake or a blow's particles.
Direction approved by Keanu on 2026-12-27; this polish of it still waits for his verdict.

## What was wrong first, so that it does not come back
- A whole-screen filter that turns the picture into two flat tones and inverts them reads as a broken screen, not as a hit.
- An even pale line round the figures reads as a selection outline. Light only the side that faces the contact point.
- White flash on the struck hides who they are. Keep about 5% of it and tell the hit with a recoil the way of the blow.
- Too weak is as wrong: thin strokes that begin inside the enemy's silhouette are never seen. Start them past the enemy.
- The picture is linear in the shader: 50% ink looks like 25%. Judge on stills, not on the number.

## The method
1. One quad over the picture, spatial shader, depth + screen texture. Rebuild the world position and test it against upright
   cylinders (hero, everyone within 14 m) and a capsule round the weapon: those pixels are never inked. Only the ground
   and the walls behind them darken. An enemy about to strike must stay as clear as the one who was hit.
2. The mark sits at the nearest points between the weapon and the enemy's axis, after the rig has moved this tick; the way is
   that of the weapon's last tips, unless it is already being pulled back.
3. Whole on its first frame, held a moment, then `(1 - x)^p`, a different `p` for ink, lines, contrast, bending and edge.
   Strokes also wear thin and fly out fast, then slow. No dither at the end: nothing is left to cut off.
4. Real time for the look (it goes on while the world is held); fight ticks for rest, crowd and hold. A hold that depends on
   drawn time breaks replays. `book()` decides at the tick, `strike()` only draws.

## Five strengths (`HitImpact`)
| | normal | heavy | critical | special | finisher |
| --- | --- | --- | --- | --- | --- |
| seconds | 0.16 | 0.30 | 0.36 | 0.46 | 0.62 |
| ink, most | 0 | 0.62 | 0.68 | 0.80 | 0.87 |
| hold, ticks | 2 | 5 | 7 | 8 | 11 |
| shake | 0.15 | 0.40 | 0.52 | 0.66 | 0.82 |
| rest, ticks | 0 | 13 | 24 | 48 | 84 |

- The finisher is only for the blow that ends a big one and the ultimate's last cut. A critical adds a second cut across.
- One that still rests gives way to the next below. Each blow adds to `crowd`; with a full crowd ink, lines and hold go down
  to about half, so ten enemies are not ten times as loud.
- One big thing at a time: where there is an impact there is no wall of light, and embers were cut by half or more.

## Two hands
- Hunter: one clean cut, few straight strokes in a narrow fan, bone and black, 0.9 of the ink, 0.92 of the shake.
- Wolf: three gouges of unequal length, bent, crooked red and black strokes leaning to one side, 1.25 of the reach.

## Checks
- `tests/impact_test.gd`: curves, order of the five, crowd, same holds at any draw rate, off when Comfort is 0.
- `tests/sync_test.gd`: on the tick a blow counts the iron is in the enemy, the mark on them, recoil and hold begin.
- Films: `hero_demo.tscn --hero=reeve --cast=one --strength=1..5 --hour=day|night --near=5.2 --turn=62 --tilt=-10 --x=4 --z=9 --clean`.
- To film the whole change use `--stand`: he may walk from two thirds of it on, and the bot does, so the end of either version never plays.
