# How our bodies move: rig and system

Read at commit 112e3ec (2026-12-27) of `claude/project-thread-lzmak4`; the files are in `game/src/vale/heroes/` once that branch is merged.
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
2. `_walk`: hips, spine and head from the phase (for the man, through `Stride`), `_spring` for landings, `_surge` for speeding up.
3. `_arms_on`: the hand on the weapon, then `_let_swing` for the free arm from its shoulder.
4. A move in `moves` (`Keyed`) takes over the pose; `_gap` fades from the last pose over a few ticks.
5. `_legs`, arms and weapon are solved and drawn.
6. Cloth, hair and chain (`Drape`, `Strands`, `Tether`) follow what was drawn, and never push back.

The simulation runs at 60 ticks. **The body must be ticked once for every tick of it, never once per drawn frame.** At f420d4c
`HeroView._draw_hero` ticks the rig at most once a frame, so at 30 frames a second a walk ran on half its ticks: 180 for
360, feet up to 1.7 m from where they are at 60. His turning is eased per frame too. Below 60 every gait is
wrong and no work on poses will show it. `frame_rate_check.gd` (see SKILL.md) plays the real scene at 30, 60 and 144 and compares.
A `delta` inside a rig is a fault.

## Speed and stride

- Metres a second = metres a stride x strides a second. A stride is two steps. `Gait` advances the phase by
  `speed / 60 / stride`, with `stride = length.x + length.y * speed`, so feet and travel cannot disagree.
- Use the speed the body really has, after walls and slopes, never the stick. Never change the speed of the game to hide a
  walk that does not fit: change `length`.
- **Room behind.** A foot goes `duty * stride / 2 + behind` behind its hip before it lifts. If the leg cannot reach that,
  the foot is dragged however well it was planted. Lift it earlier, carry it less far back, or lower the
  hips. Raise the heel first: the ankle comes forward and the leg gains room.
- **The standing pose leaks into the walk.** Feet stand one ahead of the other (`fl`, `fr` in `stand`). If the gait takes
  those as homes, one leg always trails further and limps. That offset must be gone once he moves.
- **A foot without a toe joint digs its tips in.** It rolls about the ball, so whatever lies ahead of the ball goes under the
  floor as the heel comes up: 7 to 13 cm at f420d4c. Bend the toes back at the ball, or roll about the tip.
- `Gait.ground` gives the floor height under a foot; without it the floor is flat. On slopes hips follow the lower foot.

## A way of going is data

The man's walk, and the wolf's prowl on two legs, are keyed poses: `Stride` (`stride.gd`) reads one profile per manner from
`game/data/vale/walks.json` and runs a smooth curve through the keys. `HeroReeve.go("hunter")` or `--way=` picks one. Read at
f420d4c. A new manner is a new profile, never a branch in the code. Centimetres and degrees; stride length in metres.

| Dial | Means |
| --- | --- |
| `walk`, `run` | The same dials twice; the body blends between them by speed |
| `when` | Where contact, down, passing and up fall within one **step**, 0 to 1 |
| Curves of four keys | Those four poses. The other foot's step is the same, or turned over for `x`, `hip_turn`, `hip_tilt`, `back_turn`, `back_tilt` |
| `y`, `x`, `z` | Hips up, sideways over the standing foot, forward |
| `hip_*`, `back_*` | Pelvis and spine: `lean`, `turn`, `tilt` |
| `arm`, `elbow` | Free arm, eight keys over a whole **stride** from the left foot's landing |
| `arm_out`, `hand_in` | How the free arm hangs: away from the body, hand in across it |
| `long`, `stance`, `wide`, `behind`, `lift` | Stride (`walk` + `run` x speed), share of it on the ground, width, how far back the feet work, foot height |
| `strike`, `flat`, `heel`, `push` | Foot angle landing; share of ground time when the sole is fully down, and when the heel starts up; heel angle leaving |
| `uneven` | How much smaller the right foot's step is |
| `late` | How far the back trails the hips, in strides |
| `still` | How much of the trunk's lean the head gives back |
| `heft` | How much the weapon lags the hips, up and down |
| `blend` | How fast the walk sets in and dies away, share a tick |

- Frequency is not a dial: it follows from speed and stride. Add a dial only when two manners need different values.
- Smooth keys for the hips do not make a smooth knee: the knee is solved from hip and foot. Probe after every change of key.

The wolf: `_wolf` in the same file is its prowl; the gallop has its own cosines. `prone` runs from 0 (two legs) to 1 (four), `DROPS` and `STANDS` are the speeds where it changes, `GALLOPS` holds its
runs, `_on_two`, `_lurch` and `_on_four` move the trunk.

## Changing pace

- Blend by speed and keep the phase. Never restart the stride.
- A foot in the air goes on from where it is; a foot that is down stays until its turn.
- Anticipation is drawn, not waited for: the controller obeys at once, the hips sink and the trunk leads for 4 to 8 ticks
  while it is already moving. Order: sink, lean, one hard push, then longer and quicker steps.
- Stopping: a last long step, weight on to it, trunk past the feet, then back. The gait must end when the travel ends.
