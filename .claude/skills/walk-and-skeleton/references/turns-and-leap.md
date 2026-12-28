# Turning, stopping, leaping

The rules turn a body whole and at once. That is never delayed: only the drawing is shared out over it.

## The man turns (`game/src/vale/heroes/turning.gd`, called at the end of `HeroReeve._walk`)

Each part keeps how many degrees it is short of the way the rules face. The head goes first (60% of what is left each tick, 30 degrees a tick at
most), then the chest (26%), then the hips (17%). `KnightsView` tells him where to look through `wants()`, a tick before the body turns.

- **Feet** that stand keep the way they were put down until the hips are 28 degrees in or 45 out; past that he goes round on the ball, heel up. Feet in
  the air catch up quickly (`SWINGS`). Lag in the *air* foot is what makes legs cross, not lag in the hips.
- **Everything he holds goes with the chest** (`_carry_round`): hands, pole, and what is left over from the last blow (`_gap`). Without it the pole
  whips round 45 degrees in the first tick while the chest waits.
- **Lean**: 6 degrees sideways walking, 15 running, less for a gentle bend; 13 forwards setting off and back when he stops. Keanu found 21 too much.
- The approved walk is untouched on a straight line: all offsets are 0 there.

- **Legs pass, they do not cross**: `Gait.keep_apart` leads the foot in the air round the other one, sides taken from the *hips*, not from where he faces.
  What is left is looked at as it is drawn (`HeroReeve._part_shins`): shins nearer than 11.5 cm push the free foot out. Knees point no more than 4
  degrees inwards (`kl`, `kr`), wherever the toes do.
- **A bone rolls by its hinge** (`HeroRig._hinged`), never by the way the body faces: pointing that way it has no front left and spins up to 180 degrees in a tick.

## The wolf turns (`WolfReeve._come_round`, the same `Turning`)

Head, shoulders, rump, then the tail by itself. Its trunk may lie along the ground, so the offsets are not added to `hipr` and `chestr` but to `twist`, about
the axes of the world. The rump swings about the point it turns on, its hind feet have their homes under the *rump*, and `gait.rump` turns the ones in the air with
it, or a thigh jumps sideways in the first tick. Hands on the ground keep the way they were put down (`_palms`); up on two legs hands, fork and elbows come with the
chest. `_calm` (the steady head) and the strap on its back have to come round too. In a turn a paw goes by lower under the hip; straight on nothing changes.

## A foot in the air (`Gait`)

It has a `goal`. When pace or direction changes, the goal may move 0.2 m a tick and no more, and it turns with the body. Before that a foot could be a metre
further on from one tick to the next. Once it was told to come down at once (`soon`), that stands.

## The wolf leaps (`pounce.gd`; height in `ReeveSim._arc`)

Fold to tick 5, off at 7, low (0.42 m), hands down at 17 on the tick it hits, back and head after them, hind feet at 22 and 23. From 24 it is half up and
`prone` hands over: standing it gets up from its hands, running it gallops on. Never end it on `"all": true`: that is the sudden change from flat to upright.
Crouched, the back must stay flat over the knees or the thighs go through the chest.

## Check

```
godot --headless --path game --script res://tests/turn_audit.gd [-- --only=run_180] [--who=wolf] [--lead=4]
godot --headless --path game res://tests/anatomy_audit.tscn -- --who=man --only=turning,stop_and_go
xvfb-run -a godot --path game --rendering-method forward_plus --fixed-fps 60 res://tests/move_film.tscn -- --play=run --out=/abs/dir [--bones] [--wolf]
```

Passes when: head half way round before chest, chest before hips; half way within 5, 8 and 12 ticks; lean 15 or less sideways; limbs inside each other no
worse than the version before; nothing jumps in `transition_audit`; walking straight on, the picture is the same as before.

To beat, or not to lose (2026-12-28, 16 moments of the step each): shins never inside each other for the man (least 1.9 cm of room), once by 1.9 cm for the wolf
(135 degrees at a gallop); limbs inside each other in `turning` 5 limb-ticks man, 6 wolf; a standing foot turned at most 92 degrees in a half turn at a run.
Four moments of the step are too few: they missed crossings of 9 cm.
A part measured in the body's own space seems to jump when the root turns first: measure turns in the world.
