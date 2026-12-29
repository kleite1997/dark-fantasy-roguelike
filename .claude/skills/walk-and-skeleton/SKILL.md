---
name: walk-and-skeleton
description: >
  Makes and repairs walks, runs and gallops for 3D bodies whose joints are solved in GDScript (two legs, four legs, or
  changing between them), and measures the skeleton: bones that stretch, joints that fold the wrong way, lock or snap,
  feet that slide, paws that collide. Holds the character locomotion rules: animation principles, rig conventions, how the
  system works, how to validate, and how each character moves (Pilgrim, Headsman, Hunter, wolf). Also anatomy, weight,
  cloth, chains and springs. Use when a walk looks strange, stiff or floating, a limb looks broken, cloth misbehaves, or before showing any new gait.
  Not for blows and impact (`game-feel`), sprites (`pixel-art-sprites`) or clips keyed in Blender.
---

# Walk and skeleton

A walk is judged twice: by numbers, which find a broken skeleton, and by eye, which finds a lifeless one. Do both, in that
order. A body that passes the probe can still be dull; one that fails it will look wrong however good the idea is.

| Read | For |
| --- | --- |
| [architecture.md](references/architecture.md) | Rig conventions, order of a tick, speed and stride, the dials of a manner. **First, before touching code** |
| [identities.md](references/identities.md) | How each character must move, and must not |
| [principles.md](references/principles.md) | The four poses of a walk, timing, overlap, arcs, weight |
| [gaits.md](references/gaits.md), [anatomy.md](references/anatomy.md), [physics.md](references/physics.md) | Numbers; joints of man and wolf; weight and cloth |
| [turns-and-leap.md](references/turns-and-leap.md) | Turning, setting off, stopping and the wolf's leap: how it works, its dials, its checks, what went wrong |
| [four-legs-sources.md](references/four-legs-sources.md) | Published figures for galloping, take-off and landing, with links; before a new leap, turn or stop on four legs |

No Blender, clips or outside animation tools: our bodies are code. What was looked at and why: `docs/tech/tool-verification.md`.

## Loop

1. **Measure what is there**, at every pace the game uses and through the changes between them (the worst faults sit in
   starting, stopping, turning, and going from two legs to four). From the repository root, after an import:

   ```
   godot --headless --path game --script "$PWD/.claude/skills/walk-and-skeleton/scripts/joint_probe.gd" -- --rig=res://src/vale/heroes/wolf_reeve.gd --go=1.4
   ... --go=6.5        ... --go=1.4 --turn=90        ... --go=0:0,60:1.4,200:6.5,400:0 --skip=5
   ```
   `--csv=` writes every tick, to find the moment; `--way=hunter` picks a manner. Its header lists the rest. At one steady
   pace it also prints CHARACTER: stride, width, sway, when the hips are lowest, lean, arm travel.
   It also holds hands and weapon against trunk, head and legs (each part's own shape, spikes left out; not against cloth), feet
   and paws against the floor, the weapon's height at a run, and one stride against the next.
   Then the frame rate, in the real scene: `scripts/frame_rate_check.gd`, once per rate, and compare. Its header has the lines.
2. **Name the cause** from the table below. Fix one thing, and measure again: a fix in the shared `Gait` moves every body.
3. **Look at it**: side view and the game's own camera, at game speed and at a quarter of it, with the skeleton's faults in
   mind. Compare against the last version he liked. Never change a motion Keanu approved to satisfy a limit in the probe.
4. **Show Keanu** before and after in one clip.

## Ground that is not flat

`Footing` lays each sole on what is under it; `ValeTerrain.footing()` says what that is. On stairs the hips follow the way as a whole (`ride`), not
each tread. Where two slopes meet, a sole lies on heel and tip, so ask the ground at both and not only under the ankle.
Measure with `godot --headless --path game res://tests/ground_audit.tscn -- [--on="broken stairs,bent ramp"] [--who=wolf] [--act=walk] [--ticks]`: uphill,
downhill and across, in every blow and in the change of body. A planted sole more than 5 cm in the ground is a fault. `floats` also counts a foot
that hangs still in the air for a tick, so look at the ticks before believing it.

## What a fault means

| Probe says | Usual cause | Fix |
| --- | --- | --- |
| Bone changes length | The target is out of reach; the solver clamps one joint and the next part is still drawn to the target | Lower the hips, shorten the stride or `reach`, or move the target. Never scale the bone. Clamp the foot, not only the ankle |
| Joint locks near 180, then snaps | Same, just inside reach: near straight, a small move of the hand turns the joint a lot | Keep the limb under about 97% of its length: lift the foot earlier, or let shoulder and hip move towards it |
| Knee or hock folds almost shut | Hips low while the foot lifts high, so the ankle comes up to the hip | Less lift, higher hips, or fold the hock in the air so the shin stays low |
| Folds the wrong way | Pole vector nearly in line with the limb, or ankle above hip | Build the pole from the body's own axes, never from the world or the travel direction |
| Snaps once a stride | A curve does not meet itself: swing ends at one angle, stance starts at another | Make both ends equal, then ease over the first fifth of stance |
| Knee opens until the foot leaves the ground, then turns back in one tick | Nothing bends it before toe-off; the swing starts with a corner | Solve it a little short of full length around toe-off: see "Knees" in [architecture.md](references/architecture.md) |
| Snaps on starting or stopping | A foot in the air is given to another rule with old data | On every change of rule, start from where the foot is now |
| Foot slides while down | The clamp drags it, or it is placed from the body and not the world | A foot that is down keeps its world position; the body comes to it |
| Hind and front paws run into each other | Same line, same time | Hind feet wider than the hands, then their beats further apart: [anatomy.md](references/anatomy.md) |
| Foot slides as the heel comes up | The leg is too short for how far back the foot stays | "Room behind" in [architecture.md](references/architecture.md) |
| One side is worse than the other | The standing pose, one foot ahead, is carried into the walk | Fade that offset out as he sets off |
| Foot has a point under the floor | Heel roll turns about the ankle, or about the ball while the toes stay straight | Turn about what is touching; bend the toes at the ball |
| Right at 60 frames, wrong at 30 | The body is ticked per drawn frame | Tick it once per tick of the simulation |
| The loop does not close | Something runs on its own clock, or a spring has not settled | Tie it to the phase; if it is breath or a twitch, it is meant |

## Building a gait

Work from the ground up, and stop at each step until it is right.

1. **Feet.** One phase per body, one offset per foot, a duty factor (share of the stride a foot is down). Speed is stride
   length times cadence: advance phase by distance travelled, never by time. Numbers: [gaits.md](references/gaits.md).
2. **Hips.** They fall as weight lands and rise over the standing leg: twice per stride walking on two legs. They shift
   over the foot that carries, drop a little on the side that is in the air, and turn with the leg going forward.
3. **Spine and shoulders** turn against the hips, a few ticks late. On four legs the spine bends instead: it closes as the
   hind feet come under and opens as they push. The shoulder blades slide; a shoulder nailed to the chest looks like a table.
4. **Head** stays level and looks where it is going. It gives back most of what the chest does.
5. **Free arms and tails follow.** They are swung by the shoulder, the forearm later than the upper arm, the hand later
   still. Never place a free hand on its own path: that is what makes an arm wave.
6. **Weight.** Landing costs height for a few ticks and a spring gives it back. Heavier means slower cadence, longer
   stance, less lift, not a bigger bounce.
7. **Character last.** Break the evenness: a favoured side, a head that hunts, a pause. Do it on top of a sound gait.

Weight, cloth, chains and springs: [physics.md](references/physics.md).

## Joints and bones

Which bone is which, in man, wolf and the wolf that stands up: [anatomy.md](references/anatomy.md).

- Lengths are constants. Left equals right. Write them once, in `_measure()`.
- Two-bone solving gives one hinge. It needs a pole on every tick, taken from pelvis or chest, so the bend cannot flip.
- A wolf's hind leg has three bones: knee forward, hock back, and it stands on its toes. What looks like a backward knee is
  the hock. The front leg bends elbow back, wrist forward when lifted. Upright, it keeps the same leg.
- Changing between two and four legs: blend hips, spine and head by one value; let each hand take the ground once, as a
  footfall of the new gait, and keep it there. Blending a hand towards a moving footprint drags it through the air.
- `Gait` plans feet; the rig shows them. Always measure what is shown.

## Validating

Keep the version before yours: note its commit, and film it once with the same camera and pace.

1. **Numbers**: probe at every pace, at every manner, and through start, stop, run, turn. Compare before and after; a limit
   is ours, not a law.
2. **Poses**: stills at contact, down, passing and up, from the side and the front. Check each against
   [principles.md](references/principles.md). Most faults show here, before anything moves.
3. **Motion**: slabs on the floor, at a quarter speed, then full speed, then from the game's own camera.
4. **Character**: black shapes, no weapon or cloth, side by side.
5. **In the game**: slopes, walls, quick turns, stopping, being hit. Does it still answer at once?

Go round at least three times for a new manner. Say which of these were done. A clip nobody has watched is not validated,
and numbers alone never prove that a walk looks good. **If the probe and the eye disagree, suspect the probe too**: until
2026-12-27 it counted a rolling heel as a slide and a tilted foot as a stretched shin.

## Done when

The probe is clean at every pace and change, or each FAIL left is written down with why it is meant; it has been watched at
game speed; anything Keanu approved still moves as it did; and the clip has been shown to him.
