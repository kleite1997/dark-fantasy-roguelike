# How our bodies move: rig and system

Read at commit 112e3ec of `claude/project-thread-lzmak4`; the files are in `game/src/vale/heroes/` once that branch is merged.
It is being rebuilt, so check a name before relying on it.

There is no Blender, model file, `Skeleton3D`, `AnimationPlayer` or root motion. A body is meshes made in code, placed by
code on every tick. Tools for clips, retargeting or `AnimationTree` have nothing to hold on to here.

## Rig conventions

- One unit is a metre. A body faces +Z, +X is its **left**, Y is up. Angles in poses are degrees.
- `_parts` maps a name to a `MeshInstance3D`, all `top_level`, so nothing inherits: each tick writes every transform.
  A part's origin is its joint nearer the trunk, and it hangs along -Y.
- Man: `hips chest head`, and `thigh shin foot upper fore fist` with `_l` and `_r`; `sword` is whatever he holds. The wolf
  adds `neck jaw hock`.
- **The end of a bone is not always the next part's origin.** A man's foot has its origin on the sole, 0.10 m under the
  ankle; measure his shin to `foot * Vector3(0, 0.10, 0)`. The wolf's foot begins where the hock ends.
- Lengths are set once in `_measure()`: `legs`, `arms`, `shoulders`, `hip_wide`, `hock`.
- `HeroRig._elbow(a, b, l1, l2, pole)` solves two bones; `_hang(from, to, front)` draws one.

## One tick, in order

The controller moves the body, then gives the rig `going` (its real velocity) and calls `tick(move, t, speed, floor_y)`.

1. `Gait.tick`: phase, which feet are down, where each foot is in the world, its `roll`. No body yet.
2. `_walk`: hips, spine and head from the phase, `_spring` for landings, `_surge` for speeding up.
3. `_arms_on`: the hand on the weapon, then `_let_swing` for the free arm from its shoulder.
4. A move in `moves` (`Keyed`) takes over the pose; `_gap` fades from the last pose over a few ticks.
5. `_legs`, arms and weapon are solved and drawn.
6. Cloth, hair and chain (`Drape`, `Strands`, `Tether`) follow what was drawn, and never push back.

Everything runs in `_physics_process` at 60 ticks. The drawing rate cannot change a gait, only show more or fewer of its
ticks; test it at 30 and 144 drawn frames for the camera and for stutter, not for the walk. A `delta` inside a rig is a fault.

## Speed and stride

- Metres a second = metres a stride x strides a second. A stride is two steps. `Gait` advances the phase by
  `speed / 60 / stride`, with `stride = length.x + length.y * speed`, so feet and travel cannot disagree.
- Use the speed the body really has, after walls and slopes, never the stick. Never change the speed of the game to hide a
  walk that does not fit: change `length`.
- **Room behind.** A foot goes `duty * stride / 2 + behind` behind its hip before it lifts. If the leg cannot reach that,
  the foot is dragged however well it was planted. Lift it earlier (`share`), carry it less far back (`behind`), or lower the
  hips. Raise the heel first: the ankle comes forward and the leg gains room.
- **The standing pose leaks into the walk.** Feet stand one ahead of the other (`fl`, `fr` in `stand`). If the gait takes
  those as homes, one leg always trails further and limps. Fade that offset out as he sets off.
- `Gait.ground` gives the floor height under a foot; without it the floor is flat. On slopes hips follow the lower foot.

## A way of going is data

`HeroReeve.WAYS` holds one dictionary per manner; `go(way)` applies it. Each pair is (walking, running). A new manner is a new
entry, not a new branch in the code.

| Brief asks for | Here |
| --- | --- |
| Step length, frequency | `long`; frequency follows from speed |
| Stance duration, foot lift, step width | `share`, `lift`, `narrow` |
| Pelvis height, lateral sway, bounce | `settle`, `sway`, `bob` |
| Pelvis lean, turn, drop | `hips`, `turn`, `drop` |
| Spine lean, turn, shoulder roll | `chest`, `twist`, `roll` |
| Knee compression on landing | `give`, and `_spring` in `_walk` |
| Arm swing, weapon | `arm`, `carry` |
| Head steadiness, push-off, secondary delay, blend time, weapon lag | no entry seen: fixed in the code or missing. Add one only when two manners need different values |

The wolf: `prone` runs from 0 (two legs) to 1 (four), `DROPS` and `STANDS` are the speeds where it changes, `GALLOPS` holds its
runs, `_on_two`, `_lurch` and `_on_four` move the trunk.

## Changing pace

- Blend by speed and keep the phase. Never restart the stride.
- A foot in the air goes on from where it is; a foot that is down stays until its turn.
- Anticipation is drawn, not waited for: the controller obeys at once, the hips sink and the trunk leads for 4 to 8 ticks
  while it is already moving. Order: sink, lean, one hard push, then longer and quicker steps.
- Stopping: a last long step, weight on to it, trunk past the feet, then back. The gait must end when the travel ends.
