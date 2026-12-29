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

The simulation runs at 60 ticks. **The body must be ticked once for every tick of it, never once per drawn frame.** Until c5dbedb
`HeroView._draw_hero` ticked it once a frame, so at 30 frames a second a walk ran on half its ticks, feet up to 1.7 m from
where they are at 60. It now catches up tick by tick, its turning too: at 30 the feet are within 0.10 m and at 144 within 0.04. Run
`frame_rate_check.gd` (see SKILL.md) after touching a view. A `delta` inside a rig is a fault.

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
- **A foot without a toe joint digs its tips in** as the heel comes up: 7 to 13 cm before the toes were made a part of their own.
- `Gait` plans on a flat floor. `Footing` then puts the real one under each limb: height, tilt of the sole, hips lowered as far as the lower leg needs
  and never so far that the higher one folds shut. Flat ground changes nothing. Never teach a gait about slopes.
- **Turning fast**, a leg in the air turns with the pelvis and goes round the one he stands on (`_round_the_other`), and a foot that ends up more than
  `wide` beside its own line is lifted early. Without this thighs cross at 240 degrees a second and more.
- He goes by what he is **seen** to cover (`_covers` in `HeroView`): against stone the rules want speed and get none, and a gait fed with that takes a
  step that never ends.
- Arms, claws and pole are kept out of the trunk after the gait has posed them (`Clearance`, skill `combat-bodies`). An arm swing that relies on it is drawn wrong.

## Knees, forearm, fingers, tail

As built in c5dbedb and d21f809. The probe confirms the whole; each rule by itself is the word of the thread that built it.

- The knee is solved a little short of its full length (0.97) from the last third of its time on the ground into the first half of the
  swing. Without it, it opens fully and snaps as the foot leaves.
- A free forearm follows the upper arm on a spring, and wrist and fingers follow the forearm, each with its own stiffness
  (`digits.gd`). What drives them is the movement of the arm, so a still hand is still.
- A hand on the ground: solve finger joints from the palm outwards, each held over the floor in turn, and bring the claw down on to
  it last. One pose for all fingers leaves some in the floor and some in the air. The probe finds none of either at d21f809.
- A tail needs no sine: each link takes the pelvis's direction a few ticks after the one before it.
- **Fingers count as the hand.** A hand that clears the thigh may still have its fingers in it. They are in `_fingers` (man)
  or under the fist (wolf), not in `_parts`.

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
- **A foot in the air only goes forward.** Keep its own progress; do not read it from the phase, because the time on the ground
  changes while he brakes, the progress runs backwards, and the foot lands far behind him. A foot that is down stays until its turn.
- **Braking shortens steps, it does not slow them**: cap the ticks a foot may be in the air (27 here).
- If every foot is up when he stops, one comes down at once, quicker than a normal step.
- Anticipation is drawn, not waited for: the controller obeys at once, the hips sink and the trunk leads for 4 to 8 ticks
  while it is already moving. Order: sink, lean, one hard push, then longer and quicker steps.
- Stopping: a last long step, weight on to it, trunk past the feet, then back. The gait must end when the travel ends.
