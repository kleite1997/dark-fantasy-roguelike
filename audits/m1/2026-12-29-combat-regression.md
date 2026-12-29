# Combat regression, brief phase 11 (step 9), 2026-12-29

Run by the author of the enemies and the region, not by an independent auditor. Software only, no person played it, nothing ran on Windows.

New tool: `game/tests/regress_audit.gd` (`--part=walls|groups|mess`). Before it only the arts worn first were thrown at the yard's obstacles,
and the group fights (`crowd_audit.gd`) knew no arts at all; now they do with `--arts`.

| Asked for | Checked by | Result |
| --- | --- | --- |
| Each art at thick wall, thin wall, inner and outer corner, gap, ramp, stairs, tight room | `regress_audit --part=walls`: 18 arts and ultimates, called ones too, 4 directions, near and far, 1216 runs | 0 in stone, through, under the ground or stuck; nobody struck behind stone |
| Each art against 1, 3, 5, 10; double damage | `--part=groups`, 6 turns each | nobody struck twice by one source in a tick; most blows on one from one use: 6 (The Last Sin) |
| Fights against 1, 3, 5, 10 with every art | `crowd_audit --arts`: open, chapel, keep, day and night, 144 fights | no deaths; nobody in stone; him and a foe in one place at most 1.35 % of ticks; a blow answers in 1 to 2 ticks |
| Fast inputs, interruptions, the hour turning in combos, no breath, invalid states | `--part=mess`: 16 fights of 90 s, up to three random keys a tick, played twice | see below; the same presses always ended the same way |
| Early and late parry, simultaneous attacks, guard broken, no breath | suite `guard` (48) | pass |
| Locked arts, waits, interrupted ultimates, paid once | suites `arts`, `called`, `combo`, `wild`, `curse`, `ultimate` | pass |
| Performance | rules alone, a tick: 0.2 to 0.55 ms, worst 7 ms in the cloud | frames on his PC not measured |

## Found and fixed
**The dead began inside walls.** `_open_ground` pushed them out of one wall and into the next: about one in every world, always in the chapel, the
keep or the tower, and with the seed the game uses it was both new lid bearers. It now takes the nearest place with room.
100 worlds: 64 in 60 worlds before, none now. Test: "none of the dead stands in stone when the world begins".

**White squares.** A flake of ash close to the lens was drawn as a large white square. Flakes now thin out within 3.2 m of the camera.

**The wolf caught up with its own leap in one tick.** Held in the air by a corner, it jumped 1.7 m sideways the moment the corner let go
(`--part=mess --from=105`, tick 2516, on the joint version 176b04c). A leap now carries it at most 0.85 m a tick (0.7 is the longest it plans);
if that is not enough it comes down short, as it already did. Test: "held back by a corner in the air, it does not catch up in one tick".

## Everything again, on the commit with the fix (5a266b0)
`check_poc.py`: 1055 tests, all replays, ALL CHECKS PASSED. `body_audit --every=3`: 6204 runs, 0 in stone. `yard_audit`: 24 stations, 0 faults.
`crowd_audit`: nobody in stone. `eye_audit`: 0.93 % and 3.43 % of the ticks with the camera inside stone, against 0.91 % and 0.37 % before.
The rise is one fight at the Tower of Tongues, where the bot now stands with its back to the wall for 7 s: the camera stops at its nearest
(2.2 m, over the shoulder) and that wall is not drawn, as designed. Looked at in a picture: the view is clear. `--tell` prints where.

## And once more, on the joint version (8653e5a: the above, the impacts for shield and nails, both fixes)
`check_poc.py`: 1065 tests, ALL CHECKS PASSED. `regress_audit`: walls 0 faults, groups 0, mess (8 fights) 0. `yard_audit`: 24 stations clean.
`body_audit --every=3`: 6204 runs, 0 in stone. Not repeated on it: `crowd_audit`, `eye_audit`.

## Limits
- Random keys hardly ever parry (3 in 16 fights), so parries under pressure rest on the guard suite and on `--bold`.
- `through` is only asked where the wall has nothing to go round.
- The bodies as drawn (feet on slopes, arms) are not measured here: `ground_audit`, `anatomy_audit`, `transition_audit`.
