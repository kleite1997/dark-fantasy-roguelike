# Weight, cloth, chains and springs

Nothing on these bodies uses Godot's physics engine. The simulation (`game/src/horde`, `vale`) moves by its own rules on a
fixed 60 ticks, so replays repeat; what hangs is in `strands.gd` (hair, strips), `drape.gd` (cloth), `tether.gd` (chain,
tail), solved by hand and only for show. A physics-engine ragdoll or cloth would have to stay for show too: nothing it does
may reach the simulation. These files live with the Vale; check they are there before relying on this page.

## Rules

- **Only for show, one way.** Bodies push cloth. Cloth never moves a body, a hit or a number.
- **Per tick, never per frame.** Damping and pull are written for 60 ticks; at another rate they must be converted.
- **Move, then correct.** Place by speed (this position minus the last) plus pull, then restore lengths in a few passes,
  then push out of bodies and floor, in that order. End on lengths if a chain stretches, on bodies if cloth cuts through.
- **A jump in the body is an explosion in the cloth.** After a teleport or a new body, set old positions to the new ones.
- Points on a sheet miss thin limbs between them: make the body's radius larger than half the gap between points.
- Fast limbs pass through in one tick. Move the capsule in two halves, or widen it while it is fast.

- **A limit on angles must keep the length.** Turning a link back into its cone and keeping the length it happens to have locks in
  the stretch; in fast turns the tail grew and blew up. Do angles once, after the passes, and rebuild each link at its exact length.
- **When a slow frame has several ticks to catch up, bodies take all of them, cloth only the last two** (`HeroRig.hangs`). Cloth costs most
  and nobody sees the ones between; a gait that misses ticks is wrong.

## Pull downwards

The man jumps under 27 m/s2 (`data/horde/rules.json`), chains fall at 14, cloth at 12.5, hair at 11. Faster for bodies feels
sharp to play; slower for cloth lets it trail. Keep that order: heavier things nearer to the body's own. Debris and dropped
loot should use one shared value, or they look as if they fell in different worlds.

## Weight in a movement

- Before a heavy thing moves there is a wind-up against it; after it stops, the rest goes on: hips, chest, arm, hand, cloth.
- Balance: standing or slow, the middle of the body is over the feet. Running, it is ahead of them when speeding up and
  behind when braking, so lean by acceleration, not by speed.
- In the air the middle of the body follows one plain curve. Limbs may fold, but the curve does not change.
- Landing: bend in 3 to 5 ticks, rise in 10 to 20. The higher the fall, the deeper, not the slower.
- A spring needs two numbers: how fast it swings and how soon it stops. Set damping so it passes its rest once at most for
  flesh and armour, two or three times for chain and loose hair. More reads as jelly.
- A planted staff or fork takes weight: the hand slows, the shoulder rises. If nothing changes when it lands, it is a prop.
