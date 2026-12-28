---
name: combat-bodies
description: >
  Makes and repairs attack poses of the Vale's man and wolf: weight, planted feet, grips on the pole, silhouettes that differ,
  wind-ups, recoveries, the wolf's animal way of fighting. Use when a blow looks stiff, leans back, slides, floats, has hands
  that run along the weapon, looks like another blow, or when a new art, combo or ultimate needs poses. Measures with
  pose_audit. Not for walks (`walk-and-skeleton`), hits and effects (`game-feel`) or walls (`walls-and-camera`).
---

# How a body carries a blow

Poses are keyed in `game/src/vale/arts/art_poses.gd` (`MAN`, `WOLF`), feet in `WALKS`, breath in `HEAVES`. Rules and numbers of the blow
are in `game/data/vale/arts/*.tres`. `ArtPose` puts the two together.

## Rules

1. **Feet first.** Between steps a foot stays where it is in the world and the body goes over it. A move that carries him needs a
   step in `WALKS` for each foot. Before this rule feet slid 1.5 to 4.9 m in one attack; that, not the upper body, looked false.
2. **The weight is over a foot** or is falling towards one that is about to land. More than 0.25 m outside for more than about 25 ticks looks like floating.
   With the iron in the ground, the iron carries some of it.
3. **Nobody leans back to look strong.** Lift with the legs and raise the iron; the chest stays over the feet. (Keanu's first complaint.)
4. **Hips, then chest, then hands, then iron**, two or three ticks apart. The wring between hips and chest is the wind-up.
5. **Hands hold.** `gap` is the metres between them. They run along the pole only when the blow asks for it (Guard Piercer: the
   front hand guides, the rear drives) or in a recovery. A chest that leans in brings the shoulder about 0.75 m forward: draw the hand
   near 1.0 m ahead or the elbow folds shut.
6. **One silhouette each**, recognisable in black. Decide first: which way the hips face, how high they are, which foot is ahead, where the iron
   is before and after. Two attacks that share three of these are the same attack.
7. **The blow ends somewhere.** Heavy iron goes on after the hit, is stopped by the ground, or drags him. Then he takes it back; no key
   returns straight from contact to guard.
8. **What follows starts where that one ended** (`AFTER`), never from the guard.

9. **To stand up, both feet first.** The rear foot is set down, then both knees open together and lift the hips. Hips that rise while a foot is
   in the air look hung from a string.
10. **Iron never leaves one place for another by itself.** A hand lays it on the back over the shoulder and a hand takes it from there (`CARRIES` in
   `wolf_reeve.gd`). The hold changes on ticks when the iron is nearly still.

## Beside a wall

`BodyRoom` (`src/vale/heroes/body_room.gd`) does this for every pose of both bodies. Do not write a pose, a parry or an ultimate its own answer.

- Before the joints are solved: trunk shifts, back bows for the head, hands and feet come to this side. After: the pole runs back through the hands, the
  hands come in, and only then the pole turns.
- **During a cut the pole may only tilt.** The angle and the tick of the hit stay (a sideways turn is taken back three ticks before), so the drawing still meets the foe when the rule says so. The suite
  `--only=room` proves it, also that open ground changes nothing. A new blow goes into its list.
- Stone up to 0.65 m above the ground is a step, which the feet climb. Higher is a wall, and the limb goes sideways.
- It changes the drawing only, never where he stands. A rig calls it after `_last` is stored, or it adds up from tick to tick.

## The wolf is not a man in a costume

- Head low and ahead of the shoulders, hips high or behind, chest nearly level. Upright only at the top of a movement, for a moment.
- It throws the body and the iron comes along. It overbalances, and a hand on the ground catches it (`["hl", down, stands, where, until]`).
- Uneven rhythm: long, snap, hang, slam. Never three equal swings.
- On all fours it does not fight with the fork: claws and mass. Stone stops it, both hands on it (`beast_halt`).
- After something heavy it stands and heaves. The head stays steady (Keanu: no constant shaking).

## Prove it

```
godot --headless --path game res://tests/pose_audit.tscn [-- --art=iron_verdict --ticks]
xvfb-run -a godot --path game res://tests/pose_audit.tscn -- --art=iron_verdict --sheet=/abs/a.png --at=8,20,35 --eyes=side,front [--black]
```

| Column | Ours | Before the rework |
| --- | --- | --- |
| feet slide | under 0.4 m | 1.5 to 4.9 m |
| hands run through the blow | 0, or intended | up to 0.56 m |
| lean | not under -5 degrees | to -20 |
| hand off the pole | under 0.02 m | |

These limits are ours, found by looking; they are not a standard. Numbers find faults, they do not make a pose good: look at the sheet, then at a film
in the game's own camera, with effects off.

**After a pose changes:** the sweep angles in the `.tres` are read off the drawn iron and must be measured again. The test `--only=arts` fails if the iron
is more than 0.80 m from the foe on the tick that counts; it prints the distance, aim for 0.1. Then `body_audit` and `overlap_audit --moves=art1,art2,art3` (see `walls-and-camera`).
