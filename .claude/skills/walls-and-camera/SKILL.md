---
name: walls-and-camera
description: >
  Keeps bodies, blows and the camera out of stone in the Vale, and proves it. Use when someone passes through or sinks
  into a wall, a blow hits behind one, the camera clips, jumps or shakes too much, when new scenery, moves or bodies are
  added, or before showing fights against many. Not for walks (`walk-and-skeleton`) or how a hit feels (`game-feel`).
---

# Walls, crowds and the camera

The Vale has no physics engine: `ValeTerrain` holds the solids and everything asks it. What went wrong before went wrong
because something moved, struck or drew without asking.

## Rules

1. **Never write `pos` from a move.** Him: `_go` (walking) or `_carry_him` (a move that carries him). Foes: `_carry_foe`. All end in
   `ValeTerrain.travel`: steps of 0.2 m, slides, never ends where he does not fit. A long step tested only at its end jumps walls.
2. **Who is hit is `struck(at, reach)`**, measured from where he stands, never from a point ahead of him (it may be behind the wall).
   The Last Rite passes stone on purpose.
3. **What is drawn is solid.** New scenery registers in `blocks`, `solids`, `rounds` or `posts`. `wall_audit.gd` lists drawn stone without any.
4. **A body longer than its circle says so** in `_length()`: [metres ahead, radius] for that pose (gallop, lunge, roll).
   It is pushed back gently (0.09 m a tick in a blow), so the blow looks shortened by the wall, not cancelled.
5. **Blocked means slow.** `_go` takes the speed the stone took. Otherwise the legs run on into the wall (they went 0.7 m in).
6. **Head on into something round**, he is led to one side. Sliding alone leaves him stuck.
7. **Camera** (`ValeEye`): wide feelers see the wall before the middle does; in fast (45 m/s at most), out late and slowly;
   thinner than 2.6 m is looked past; nearer than 2.2 m it goes over the shoulder. A cinematic chooses its side once and keeps it.
8. **Shake** has a direction and tires: a combo must not add up. Multiply by `Comfort.shake`; flashes by theirs.
9. **Night legibility** is a second light on layer `ValeView.BODIES` only. Do not raise the ambient light: Keanu wants it dark.
   Edges come from lights behind the body (`light()` in the body shaders), in that light's colour. Never from a hard `step()` emissive
   rim: it paints whole flat panels white, the outlines he asked to be rid of.
10. **A crack too narrow for a body** cannot be solved by pushing it out: he goes back to the last place he stood free (`_step_clear`),
   and an end of him that does not fit backs up along his facing (`_make_room`).
11. **Stone between the camera and him opens round him** (`ValeView._uncover` sets the global `him_at`, `vale_stone.gdshader` cuts). The
   camera does not have to dive for every post. Only stone does this: rocks, trees and hills do not. New scenery that can hide him uses that shader.
12. **Ask for room before a body grows.** `ReeveSim.room_near()` before the change begins; no room, nothing begins, nothing is spent, told once.
   A new form or a big ultimate asks the same way.
13. **Metal gleams in its own colour** (`paint` in `vale_plate`): a white gleam turned the dark legs white, seen only from the side. Look at
   him from the side and front too (`arts_show.tscn`), not just from behind.

## Prove it

Look with F3 (or `--colliders`), F3 again (or `--colliders=fight`) for blows (yellow coming, red counting), path and states; `--wall-log` prints whoever stands in stone. From `game/`, with `godot --headless --path .`:

| Question | Run |
| --- | --- |
| Is all drawn stone solid? | `--script res://tests/wall_audit.gd -- --list` |
| Does he pass or stand in a wall? | `--script res://tests/body_audit.gd -- --every=3` (must be 0, exit 1 if not) |
| Does he stay sound at every kind of obstacle, changing body included? | `--script res://tests/yard_audit.gd -- [--only=closet] [--tell]` (must be 0) |
| Which parts only look inside? | `res://tests/overlap_audit.tscn -- --every=24` |
| Does the camera clip or jump? | `--script res://tests/eye_audit.gd` |
| Do 1, 3, 5, 10 foes overlap, or delay a command? | `--script res://tests/crowd_audit.gd` |
| Can he and the foes be told from what is behind them? | same still with `--mask=him` or `--mask=foes`, then `python3 tools/vale/contrast.py STILL MASK`; new masks after any change of camera or pose, old ones lie |
| How much of him is really seen, counted in the picture? | `res://tests/sight_audit.tscn` with a picture (its head tells how); compare two versions by copying it into a worktree of the old one |
| How fluid is it on a real card? | game with `-- --bench=C:/path/file.txt` |

The yard is a playable place: `res://scenes/vale.tscn -- --yard=stairs`. A new kind of obstacle is a new line in `YardTerrain.STATIONS`.

Keep the two apart when reporting: `body_audit` is passing through, `overlap_audit` is only the picture. The picture is kept out of stone by
`BodyRoom` (see `combat-bodies`); `overlap_audit` skips stone up to 0.65 m, which is a step. `--tell` prints where each limb went in.
Add a case to `wall_test.gd` for each new kind of solid or move, then film it: `--stand=x,z,yaw --push=0:1 --do=60:light --colliders`.
Scripts run with `--script` have no autoloads: anything that builds a view needs a scene (`overlap_audit.tscn`).
