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

Keanu did not approve this leap (2026-12-29); `--leap=old` still shows it. His choice is B, Investida Predatoria, the default now. A and C are
kept, not deleted (`--leap=a|c`), C for a heavy art of the wolf. Never let it chase prey once its feet are off the ground.

## A leap of a big four-legged animal (`vault.gd` the rules, `bound.gd` the drawing)

What the studies on dogs, cats and cheetahs agree on, and what made ours read as one:
- It is one more stride of the gallop. The hind feet come down almost together, close under a back that has rounded; nobody stops to jump.
- The speed is given while the hind feet stand, in 4 to 5 ticks. After that nothing adds to it: one speed on, one pull down. A leap that is
  drawn along an arc of fixed length floats when it is short and is pulled by wires when it is long.
- At the push the hind leg is one line: trunk 20 to 35 degrees up, hock opened (`hock`), feet well behind the hips. The arms hang from lifted
  shoulders and only then reach out.
- The trunk tips over on the way, so the hands come down first. Elbows and breast sink (`dip`, started with the speed it really fell at), the
  hind feet land close behind the hands, and they push next: `hands_over` gives the gallop its phase from there.
- Faster and longer is flatter. Heavier is a longer gathering, a deeper landing, not a slower fall.

Dials: `Vault.WAYS` (ticks of gathering, speeds, fall, `short`: where it comes down before its prey), `Bound.KEYS` (poses on 0 to 30),
`Bound.TAKES` (how hard the landing is). Aim is settled when the feet leave the ground; only the ground lets it turn. It bites when claws or jaws
reach, in the air or on the run after it.

Over things (`Vault.measures`, `_flies_to`; the attack: `_reaches`): while it gathers it flies the arc ahead of time, ends of the body included, and
takes the least height, then the least slowing, that gets over. On open ground nothing changes. Too near for an arc it goes straight up along the
stone and presses on over the edge (`PRESSES`), only while the stick is held that way. `tips`: nose up on the way up, rump up on the way down.

What went wrong:
- Low and flat, the approved B got over no wall of 0.9 m from any distance, and no film on open ground showed it: run `hurdle_audit`.
- Stone it ran against threw its speed back, and it leapt backwards at full height. The way is where it faces (`_onward`), not `vel`, once they differ.
- A shorter gathering made the head drop 0.3 m in one tick. A gathering of 5 ticks has room for a dip of 8 cm, no more, and its limbs need all of it
  to leave where they were. `transition_audit --who=wolf --from=run,turn,stop --to=jump --every=2` finds it; a gallop at a steady pace does not.
- At prey up a steep slope the ground came up under it while it still rose; the landing asked only while it fell, so it went 15 m past. Whoever is
  higher than `HIGHEST` can carry it is not reached.
- The pose stood still for two ticks as it left the ground: the push is quick, the air slow. The stretch follows the push at once (`pow` in `Bound.draw`).
- Hands that hang from the wrist (over 40 degrees) in the air look dead. They trail a little, then open.
- The attack ended by its own clock (31 ticks) in the middle of a long leap, and no landing could bite. Whoever moves a body for a variable
  time must keep `action_len` ahead of it.
- A dummy that stands still hides all of that: `leap_audit` on the real map, with the dead that walk, showed 4 bites in 100.
- A leg stretched out behind bends its knee up if its pole points forward: `belly` turns the pole with the hips.
- A fork's side and an arm's roll taken from the ground flip when the trunk goes past level: take them from the chest and the hinge (`_loose`).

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
- `res://tests/vault_audit.tscn -- [--leap=a] [--kinds=hop,leap] [--log=hop:0]`: worst turn of each part in a tick, feet that slide while they
  stand, claws or jaws to the prey at the bite, snout inside it, and how far the fall is from a true one (0.0).
- `res://tests/hurdle_audit.tscn -- [--only=wall] [--each=12] [--leap=old]`: walls, blocks, ledges up and down from 12 distances. All 12 but the 3 m wall.
  Claws and feet brush stone by up to 20 cm at walls of 1.2 to 1.8 m, as with the old leap.
- `move_film --play=hop --stone=1.2,8.6[,half depth]` puts a wall in its way.
- `leap_audit` also takes `--leap=`; `move_film` has `hop`, `leap`, `leap_run`, and `--every=3 --from= --to=` for quick stills.
- A blow thrown out of the gallop must stay low. `RAKE` used to stand the wolf up within 2 ticks (chest nearly level at the hips, raised hand at 1.80 m):
  head up 0.6 m, right forearm 0.34 m in one tick. A longer blend cannot mend that, the blow lands on tick 5: the wind-up key itself has to lie between
  the gallop and the bite. Keep where the hand is on the tick it lands (z about 1.08), and give the hand a key halfway through the stroke.
- A leap that is only being gathered must die with the action: a wound changes `action`, but the vault carries on unless `ReeveSim._move` stops it.
