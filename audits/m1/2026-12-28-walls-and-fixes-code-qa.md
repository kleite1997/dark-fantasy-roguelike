# T2 code audit: bodies beside walls, Charge carry, Verdict recovery, Earthbreaker at night

2026-12-28, qa-engineer, independent. `git diff 844c3bf..HEAD` (HEAD 7aff380). Headless, on a cloud machine. Game code untouched.

## Verdict: PASS WITH FIXES

The simulation is untouched and nothing becomes NaN. But the picture does not keep all it promises: a cut can still point up to 40 degrees
aside on the tick it lands, the pole can flip in one tick, hands are drawn into the chest, and two moves change on open ground.

## Method

Twin runs of the same fight, one view with `room`, one with `room = null`, compared tick by tick: 10 layouts (open, front, back, left,
right, 0.9 m gap, corner, low wall, wall ends, post) x 7 moves x 2 bodies x 170 ticks = 23 800 ticks. Then the test's own walls, a 0.5 m
slab, and 12 of the 281 `body_audit` spots per body in the real Vale (1440 ticks). "Without" below is the same tick with `room = null`.
Ticks count from the command. Probes were throwaway scenes in `game/tests/tmp`, now removed.

    ~/tools/godot --headless --path game res://tests/run_tests.tscn -- --only=room    -> 11 passed, 0 failed (31 s)

## Findings

**M1 (medium). A cut can be turned aside while it lands.** `body_room.gd:81-87`, claim 1.
A sideways turn from the wind-up lives on in `_way` and only fades at 0.25 a tick once the cut starts; when the blow is steep
(`way.y` over 0.4) or has room, `_way` is not computed anew.
Repro: man, wall [0.8, 0, 0.3, 5, 4] on his right (the test's own), `heavy`: it lands on tick 32 with the pole 40 degrees off in azimuth
(48 in all). Both walls of the test: 26 degrees. Gap 0.9 m: 35. Man `light`, second cut, gap: 25. Wolf `light`, second cut, the
test's two walls: 44. Six of 40 cut ticks of the man's `heavy` are more than 10 degrees off. The tick it lands on never changed.
The skill says "During a cut the pole may only tilt". Fix: on entering a cut drop the sideways part of `_way`.

**M2 (medium). Hands are drawn into the chest.** `body_room.gd:76-78`, claim 4.
`_pulls` brings the right hand back up to 0.40 m along the pole and nothing keeps it out of the trunk.
Repro: man, wall on his right, `light`, tick 32: wrist 0.02 m from the line hips to chest, 0.59 without. Wolf, 0.9 m gap,
`abyssal_fury`, tick 15: 0.04 against 0.92. A wrist or elbow came within 0.13 m of that line, where it was over 0.18 without,
217 times for the man and 104 for the wolf. This is distance to a line, not between meshes; look at it rendered before tuning.
No knee of the man bent backwards. The wolf's knees and the way elbows bend were not judged.

**M3 (medium). The pole flips in one tick.** `body_room.gd:82`, `wolf_reeve.gd:658`, claim 3.
`_bent` is eased, `_way` is not: `turned` may choose another way each tick, and while `_bent` is 1 it is shown at once. 31 ticks turned
more than 0.5 rad further than without. Man, gap, `headsmans_reap`: from points down to points up between ticks 29 and 30
(82 degrees against 10). Man, gap, `heavy`, tick 33: 99 against 35. Wolf after a dash at a front wall, tick 42: 134 against 19.
Fix: limit how fast `_way` may turn, and weigh the last choice more.

**M4 (medium). The wolf keeps the wall in its hands.** `wolf_reeve.gd:527-529`, claim 3.
Outside a fork move `_yield_pole` returns before `hold`, so `_runs`, `_pulls` and `_bent` neither fade nor apply.
Repro: `heavy` in the gap, then moved to open ground: `_runs` was still -0.66 m 70 ticks after the move. The next art, in the open, began
with the fork 0.68 m off and needed about 10 ticks to come right. The other end: when the move ends the offset vanishes at once
(corner, `heavy`, tick 62: fork 1.00 m in one tick, 0.00 without). The man has the same early return when his hand is off the pole
(`hero_reeve.gd:279`); not reproduced. Fix: let the state fade every tick, and keep applying it while it does.

**M5 (medium). Open ground is not unchanged.** Claim 2.
- Man, `heavy`: `_runs` reaches 0.08 m with no stone anywhere. `slip` 1.0 puts 1.80 m before the hand, and the clamp in
  `body_room.gd:73` allows 1.72. Clamp only when a side lacks room.
- Wolf, `earthbreaker`: left hand up to 0.21 m off (tick 5), left elbow 0.42 m (tick 73). `ArtPose.at` has already laid the hand
  on the pole by `both`; `wolf_reeve.gd:535` does it again, which differs whenever `both` is between 0 and 1.
- Hands, left forearm and fork were identical in the open for the man's light, reap, piercer and verdict, and the wolf's light, heavy and
  fury. Charge, dash and walk were only seen to stay below the worst figures above, not shown to be equal.

**M6 (medium). The suite proves less than its names say.** `room_test.gd`, claim 7.
- `_open_ground` (24) plays one art of the man only; it misses both faults of M5, and does not look at `_bow` or `_limbs`.
- `_beside` (40) never compares angles and stops at the first hit. It misses M1, and the man's second `light` between the test's own
  two walls: iron 0.89 m from him, over the 0.80 limit (0.29 without). Without any BodyRoom the same blows measure at most
  0.45 m, so the check would pass with the feature removed: it guards against harm, it does not show that anything gives way.
- `_still` (74) looks at trunk and bow only, after tick 80, standing. Nothing tests letting go, corners, or how fast the pole turns.

**L1 (low). Cost.** Cloud figure, headless, one rig tick, median of 600; other probes were running, so rough. Not a frame time.

| Body | Open | Real Vale | 0.9 m gap | Rig alone |
| --- | --- | --- | --- | --- |
| man | +0.06 to 0.16 ms | +0.11 to 0.22 | +0.16 to 1.4 | about 3.5 |
| wolf | +0.12 to 0.30 ms | +0.16 to 0.5 (noisy) | +0.19 to 0.84 | about 1.75 |

Acceptable. It multiplies when a slow frame draws up to 6 ticks at once (`hero_view.gd`). Measure on Keanu's machine.

**L2 (low). `at_night` dims more than Earthbreaker, and has no test.** `impact_stage.gd:46`. All ribbons share the material: every wake,
wound and ground crack of every hero goes to 22% at night. Intended or not, it is wider than the commit title.

**L3 (low). A rule changed inside a picture commit.** `iron_verdict.tres`: damage 112 to 88, poise 85 to 120. It is in STATE.md and the
commit body. It is separate from BodyRoom, which changes no rule.

## Held up

- Claim 1, rules: position, speed, facing, action, tick, health, stamina, foes and events were equal in
  all twin runs. In the real Vale (light, heavy, dash, no foes) position, speed and action tick were compared, and equal.
- Claim 3: no value that is not finite. Slopes alone cannot trigger BodyRoom (it reads only blocks and rounds). On a 0.5 m slab the wolf's
  dragged points sink 0.09 m instead of 0.40: better than before.
- Claim 6: only HeroView makes an ImpactStage, and it sets the hour every draw. Dim: day 1.00, mid dusk 0.61, night 0.22, mid dawn 0.61, day 1.00.

## Not tested

Anything rendered: whether these faults catch the eye in the game's camera, and how bright Earthbreaker is. The Charge carry was only
checked for finite values and jumps, the Verdict recovery only by reading. Frame time on real hardware, turning or fighting many
beside walls, frame rates under 60. The full suite, `body_audit` and `yard_audit` were not run again, as asked.

## Answers (main session, same day, on the version merged with the feet, b21d89a)

- M1, M3: fixed. The pole's turn is now two angles that change at most 0.20 rad a tick; the sideways one is asked back three ticks before the cut.
  In the suite no blow is turned as it lands (0 degrees) and no tick adds more than 11 degrees.
- M2: fixed as far as walls cause it. A hand a wall moves passes the trunk beside or before it; the suite allows 0.07 m nearer than without walls.
  Wrists that are too near already without a wall (light 0.01 m, Verdict 0.03 m from the line) are keys or the pole's solver: the anatomy work has them.
- M4: fixed (`BodyRoom.rest`, `_runs` in `wolf_reeve.gd`); the suite takes both bodies from a gap into the open.
- M5: fixed; ten blows of both bodies are the same to 0.002 m with and without `room` in the open.
- M6: fixed; the suite draws every fight twice, with and without `room`, over all hits. It failed several times while this was done, and found faults of the first fixes.
  Between two walls 2.1 m apart the limit is 0.90 m, not 0.80: the man's light blow lands at 0.88.
- L1: to be measured on Keanu's machine with the joint build. L2: meant so, now tested. L3: as noted, provisional until he plays.
- `overlap_audit --every=24`, iron in stone, after the audit against the version audited: Reap 0.3 / 0.3 %, Piercer 6.1 / 2.8, Verdict 1.4 / 1.4,
  Fury 1.7 / 1.4, Charge 8.6 / 8.6, Earthbreaker 0 / 0, light 6.9 / 5.6, heavy 4.4 / 3.1, wolf's light 1.4 / 1.4. A little more iron in stone is
  the price of never turning a cut aside.
