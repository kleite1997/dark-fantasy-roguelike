# Audit: rework of the six arts, code (T2, independent)

- Target: `git diff 70a83cc..c79f00c`, branch `claude/project-thread-spz2j8`. Auditor did not write it. Paths below are from `game/`.
- Verdict: **pass with fixes.** H1 and H2 before it is merged; both are in Beast's Charge. The other five arts are sound.

## Findings

### H1 (high) A charge that reaches stone at speed does not stop: `beast_halt` hardly ever plays
`src/vale/arts/art_runner.gd:95` (`advance(much) < much * 0.25`), with `vale_sim.gd` `_go`/`_make_room` and `beast_run.tres`.
- `_make_room` pushes the wolf back 0.09 m a tick. `advance` brings him forward 0.09 m again and counts that as progress. At full speed the
  limit is 0.060 m, so `stopped` stays false. Logged on run tick 41: asked 0.238, returned 0.090, net movement of the tick 0.
- Test yard, wall 7 m ahead with half depth 0.6 or 2.0: stuck at 0.49 m from the face until tick 48, then `beast_strike`, a leap into the wall. Half depth 0.3:
  `beast_halt`, but after some nine ticks of creeping in.
- The Vale, 15 charges at a wall 4 to 7 m ahead: 12 end in `beast_strike` facing stone, 2 in `beast_halt`, 1 in the open. Muzzle point inside
  stone 16 ticks a run on average. Drawn body (thick wall 7 m off): in stone 40 of 113 ticks, head 0.60 m deep.
- Contradicts the art's text ("Stone it only runs into"), ADR 0015's amendment and the skill.
- The grinding is older than this diff (same limit, old build 14 of 15 facing stone); the halt built on it is new.
- Suggested: measure net progress along `action_face` from tick to tick, or stop on contact of the muzzle, not of the middle.

### H2 (high) `gathers` makes a charge begun beside stone halt at once with the way free
`beast_run.tres` (`gathers = 12`), `art_runner.gd:95`. The first step is only 0.018 m, so a small push from `_make_room` cancels it: `stopped`, then
`beast_halt` from tick 2. Of 281 charges begun beside stone in the Vale, **32 (11%)** halt at once although the same charge with
`gathers = 0` goes over 3 m further. Example: (0, 3, -92) facing (-1, 0, 0): 0.9 m instead of 10.7 m. Costs stamina and blunts the art.

### M1 (medium) One hind foot flies 1.4 m forward and back, twice in each open charge
`src/vale/arts/arts_view.gd:59` now feeds `going`; this wakes a fault in `src/vale/heroes/gait.gd` `_step`. On run ticks 20 and 40 the left
foot's phase wraps while it is at 0.95 of its swing, the landing place is worked out for a whole stride later, and `gait.feet[0].at` is 4.0 m ahead for
one tick. Drawn foot: 1.43 m, then 1.44 m back. At 60 pictures a second, every time. An ordinary run: none in 180 ticks.

### M2 (medium) No test asks for `beast_halt`
`tests/arts_test.gd` never names it. "stops at a wall" and "strikes sparks" stay green when the wolf leaps into the wall, because
`beast_strike` scrapes too. Wanted: a charge from 5 to 8 m at a thick wall ends in `beast_halt` within a few ticks of contact; one
begun beside a wall and going away from it does not halt.

### M3 (medium) The wolf's right hand is pulled back for a pole it is not holding
`arts_view.gd:68` and `art_pose.gd:85` apply `_in_the_way`/`short` to poses without the fork. Near a wall `short` is up to 0.81: right hand 0.16 m
short of the stone in `beast_halt` and 0.35 m back in `beast_strike` (tick 9), left hand unmoved. "Both hands on it" is one hand. Skip it for poses not in `WolfReeve.FORKED`.

### M4 (medium) The skill's own limits are not met, and its audit does not measure the real charge
`.claude/skills/combat-bodies/SKILL.md`, `tests/pose_audit.gd`.
- `beast_charge` slides 0.55 m (limit 0.4). Weight outside the feet: Iron Verdict 51 ticks, Sentence 26 (rule 2 says about 25).
- `beast_run` is skipped (no pose), and `beast_strike`/`beast_halt` are begun from standing, not from the gallop. So M1 is invisible to it.
- `overlap_audit` begins each move already at the wall, so H1 is invisible to it as well.
- The skill says the test fails "if the iron is not in the foe"; the test allows 0.80 m (`REACHES`).

### L1 (low) `ArtStep.gathers` has no guard
`src/vale/arts/art_step.gd:18`. Total equals `metres` only while `gathers` <= ticks in the step. 3 ticks, gathers 5: twice the metres. gathers = 2 x ticks: division by
zero, infinite. It also silently overrides `ease_out`. No shipped file is affected (all 13 steps sum exactly). Add it to `Art.faults()`.

### L2 (low) The wolf half stands up as the run begins
`src/vale/arts/arts_wolf.gd:12` sets `_fast` to 8, but `WolfReeve.tick` clears it while the pace is under `DROPS` (4.6 m/s), which `gathers` now makes the
first ticks. `prone` 0.96 to 0.79, and `gait.active` goes 4, 2, 4 on run ticks 2 to 5.

### L3 (low) Planted feet use the height of his middle, not of the ground under them
`art_pose.gd:47,56`. On slopes in the Vale a foot is up to 0.59 m in the ground (0.60 before the rework): not a regression, but standing feet do follow the ground.

### L4 (low) Data without effect
`beast_strike.tres` `mark = 1` (ARC): `_show_blow` draws ARC only for SWEEP, and the blow is now LINE. It has no claw stroke either, so nothing hangs in the air. Intended? `out["spot"]` in
`pose_audit.gd` is never read.

### For Keanu, not a fault
Iron Verdict and the charge's blow went from sweeps to lines: of five foes side by side 2.4 m away each now hits 2, before 4.

## Looked for and not found
- Old state in `ArtPose`: arts cut at ticks 1, 3, 8, 20, 30, he is moved 2 m, same art again, drawn every 1, 2, 4, 7, 9 ticks (4 arts, 100 runs): no planted limb left behind.
- Drawing feeding the rules: same `state_string` with no view, 60 and 20 pictures a second (4 arts).
- Single foes missed: 77 places for each art; nothing in front that the old build hit at close range is now missed.
- `ArtPoses` order: every pose in `AFTER` stands before the one that needs it.

## Run in this session
- Whole suite: 430 passed, 0 failed. `--only=arts`: 97 passed, 0 failed.
- `pose_audit` all arts, new and old build. `overlap_audit --moves=art1,art2,art3 --every=24`, both: body in stone lower in all six rows; fork lower in four, for the man's third art up from 22 to 29%, his first unchanged.
- Own probes in `/tmp/qa` (`a` to `j`; not kept in the repo). Old build: `git archive 70a83cc`.

## Not run
Pictures, sheets and films (nothing here was judged by eye); `tools/check_poc.py`; `body_audit`; frame time. By reading only: death and transformation in the middle of an art
(`art()` is null then; the suite covers the rules, not the picture), hit-stop, stairs.

## What was done about it (by the author, not the auditor)
- **H1, H2** fixed: headway is counted from tick to tick; stone must be in front of him for three ticks. The auditor's own probe, 281 charges in the Vale:
  0 end in a leap at a wall; halts with nothing ahead from 32 to 12, all after 10 ticks or more of being wedged.
- **M1** fixed in `gait.gd`: a foot nearly down lands where it is. **M2**: `ArtsTest._halts` (3, 5 and 8 m, thin and thick, and beside a wall).
- **M3** fixed: only a hand that holds the pole draws in. **L1, L2** fixed. **L4** removed.
- **M4**: the limit for the weight is now stated as more than 0.25 m; the iron in the ground is not counted as a support. The skill now says what the test allows (0.80 m).
- **Open: L3**, feet on slopes sink as before. A foot in the ground needs the height under each foot; not done.
