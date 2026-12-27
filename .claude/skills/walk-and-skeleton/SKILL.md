---
name: walk-and-skeleton
description: >
  Makes and repairs walks, runs and gallops for 3D bodies whose joints are solved in GDScript (two legs, four legs, or
  changing between them), and measures the skeleton: bones that stretch, joints that fold the wrong way, lock or snap,
  feet that slide, paws that collide. Covers anatomy of man and wolf, and weight, cloth, chains and springs. Use when a walk
  looks strange, stiff or floating, a limb looks broken, cloth misbehaves, or before showing any new gait.
  Not for blows and impact (`game-feel`), sprites (`pixel-art-sprites`) or clips keyed in Blender.
---

# Walk and skeleton

A walk is judged twice: by numbers, which find a broken skeleton, and by eye, which finds a lifeless one. Do both, in that
order. A body that passes the probe can still be dull; one that fails it will look wrong however good the idea is.

## Loop

1. **Measure what is there**, at every pace the game uses and through the changes between them (the worst faults sit in
   starting, stopping, turning, and going from two legs to four). From the repository root, after an import:

   ```
   godot --headless --path game --script "$PWD/.claude/skills/walk-and-skeleton/scripts/joint_probe.gd" -- --rig=res://src/vale/heroes/wolf_reeve.gd --go=1.4
   ... --go=6.5        ... --go=1.4 --turn=90        ... --go=0:0,60:1.4,200:6.5,400:0 --skip=5
   ```
   `--csv=` writes every tick, to find the moment. Its header lists the rest.
2. **Name the cause** from the table below. Fix one thing, and measure again: a fix in the shared `Gait` moves every body.
3. **Look at it**: side view and the game's own camera, at game speed and at a quarter of it, with the skeleton's faults in
   mind. Compare against the last version he liked. Never change a motion Keanu approved to satisfy a limit in the probe.
4. **Show Keanu** before and after in one clip.

## What a fault means

| Probe says | Usual cause | Fix |
| --- | --- | --- |
| Bone changes length | The target is out of reach; the solver clamps one joint and the next part is still drawn to the target | Lower the hips, shorten the stride or `reach`, or move the target. Never scale the bone. Clamp the foot, not only the ankle |
| Joint locks near 180, then snaps | Same, just inside reach: near straight, a small move of the hand turns the joint a lot | Keep the limb under about 97% of its length: lift the foot earlier, or let shoulder and hip move towards it |
| Knee or hock folds almost shut | Hips low while the foot lifts high, so the ankle comes up to the hip | Less lift, higher hips, or fold the hock in the air so the shin stays low |
| Folds the wrong way | Pole vector nearly in line with the limb, or ankle above hip | Build the pole from the body's own axes, never from the world or the travel direction |
| Snaps once a stride | A curve does not meet itself: swing ends at one angle, stance starts at another | Make both ends equal, then ease over the first fifth of stance |
| Snaps on starting or stopping | A foot in the air is given to another rule with old data | On every change of rule, start from where the foot is now |
| Foot slides while down | The clamp drags it, or it is placed from the body and not the world | A foot that is down keeps its world position; the body comes to it |
| Hind and front paws run into each other | Same line, same time | Hind feet wider than the hands, then their beats further apart: [anatomy.md](references/anatomy.md) |
| Foot under the floor | Heel roll turns about the ankle | Turn about the toe that is touching |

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

## Done when

The probe is clean at every pace and change, or each FAIL left is written down with why it is meant; it has been watched at
game speed; anything Keanu approved still moves as it did; and the clip has been shown to him.
