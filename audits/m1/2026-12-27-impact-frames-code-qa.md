# Impact frames: code QA (T2)

Date 2026-12-27. Range `5517f3b..7caf43a`, impact/change files only (wall and collision code left out). Auditor: `qa-engineer`.

**Verdict: pass with fixes.** H1 and M1 to M3 before merge. H2 before `refined` is ever switched on.

## What was run (all headless, nothing rendered)
| Command | Result |
| --- | --- |
| `godot --headless --path game res://tests/run_tests.tscn -- --only=impact,sync` | 42 passed, 0 failed |
| full `run_tests.tscn` (in a private copy, `/tmp/qa/cur`, same `src`) | 332 passed, 0 failed |
| Vale bot, `--at=graves`, night and day, 1802 frames, `--fixed-fps` 60 / 60 / 20; same on `5517f3b` | same state at each rate, both builds |
| Probe: bot against 10 tough foes, 900 ticks, day and night, 144 / 60 / 30 / 15 fps; same on `5517f3b` | same holds and state at each rate, both builds |
| Probe: 300 random blow timings through the real `_landed`, `_show_impact`, `strike` | **holds differ below 50 fps** (H1) |
| Probe: ultimate as the wolf, `refined` off and on | **ears stay flat when on** (H2) |
| Vale bot, `--careless`, 4500 and 6000 frames | no script errors; end states below |

The careless run was dead at frame 4500 and up again at 6000 (`deaths=1`, 33 kills), through a nightfall. Godot reports resources still in use at exit; `5517f3b` does the same.

The copy was needed because the class cache of the shared checkout (`game/.godot`) did not know `WallSight`: there `vale.tscn` fails to parse until `--import` is run. The cache is git-ignored, so this is the machine and not the branch.

The probes were throwaway scripts and are not in the repository.

## High
**H1. Hold ticks depend on the frame rate.** `hero_view.gd:139,144` pick strength and hold from `impact._last` and `impact.crowd`, but these are written only by `strike()`, called from drawing (`hero_view.gd:111`). At low rates the blow is booked at a later tick, or two blows are booked as one. `hit_impact.gd:73` also returns early on `life`, which is real time, and so skips `_last`.
Sequences of 300 whose holds differ from 60 fps:

| Timing | 50, 144 fps | 30 | 20 | 15 | 10 |
| --- | --- | --- | --- | --- | --- |
| blows 1 to 25 ticks apart | 0 | 2 | 18 | 62 | 102 |
| blows 13 to 30 ticks apart | 0 | 0 | 0 | 3 | 13 |

Example at 30 fps: a heavy blow holds 3 ticks where 60 fps gives 1. The simulation skips held ticks, so a replay can part ways. It was not seen in the whole-fight runs: rare, but real. Fix: do the booking (rest, crowd, tick) in `_landed`, by `sim.t` only, and leave `strike` to drawing.

**H2. With `refined` on, the wolf's ears stay flat after every ultimate.** `wolf_reeve.gd:508` sets `pinned` only while the move is `rise` and past tick 124; the rite stops at 154 (`knights_view.gd:184`), before the ears begin to come up at 160. Only `BodyChange.finish` clears it. Measured: `pinned` 1.00 at the end of the rise and still 1.00 about 360 ticks later. `refined` is off by default, so players do not see it now. Leaving the change early, by running, takes the same path (read, not run). Fix: let `pinned` decay whenever the move is not `rise`.

## Medium
**M1. Foes who were not struck are inked over.** `hero_view.gd:113-117` protects only foes in `_jerks`. A foe winding up beside him sinks into the ink with the scenery: up to 87% dark for the last blow, whose reach is wider than the picture is tall. `hit_impact.gd:117` also keeps only 7 bodies, him included, so in a crowd some of the struck go dark too, in no chosen order. This is against "without hiding fighters". By reading; needs a picture. Fix: pass the nearest foes, struck or winding up first.

**M2. `refined=false` is not exactly `5517f3b`.** The ears are now a mesh of their own (`wolf_reeve.gd:445-456, 971`). `vale_hero.gdshader` takes its grain from the local vertex position, which has moved by (0.066, 0.092, -0.024), about 2 cells of grain; `lift` also went from 1.6 to 0.9 (almost no effect). Shape and place are the same, the speckle is not. The rest of the `refined` branches come to nothing when off. By reading. Fix: build the ears into the skull when `refined` is off.

**M3. Some impacts play on air.** `burst` (`pierced_view.gd:267`, `k > 0.3`) calls `_landed` up to SPECIAL without looking at `e["n"]`, so it plays, and stops the world, with nobody in reach. The header of `impact_test.gd` says "nothing plays on air", but no test checks it.

## Low
- **L1.** Pausing or opening the map during an impact gives `delta` 0 (`vale_lab.gd`, `_process`): the ink stays on screen until play goes on.
- **L2.** `Comfort.shake` and `HordeView.shake_way` are never read. Setting shake to 0 does nothing.
- **L3.** The shader reads depth the Forward+ way (`vale_impact.gdshader`, `theirs`). Under `gl_compatibility`, which `project.godot` names for cloud capture, depth needs `* 2.0 - 1.0`, so bodies would not be spared. Not run.
- **L4.** The screen texture holds only opaque things. No blended material was found in the Vale today; one added later would vanish during every impact.
- **L5.** `run_tests.gd:15`: an unknown name in `--only` calls a null and never reaches `_finish`. By reading.
- **L6.** `capture_service.gd:25`: drawing stays off after the last captured frame unless `--quit-at` is given.

## Missing tests
- Same holds at different draw rates (would catch H1).
- `impact_test.gd:89` turns `refined` on after the wolf is built, so `RISE_LATE` is never tested, nor the rite (H2).
- `refined=false` against the approved change.

## Looked at and found sound
- Effects end by themselves; strokes and ink reach zero on their curves.
- `_jerks` empties itself after 0.6 s; a foe who dies mid-effect leaves the lists safely.
- A new world makes a new view, so no impact state is carried over.
- Comfort at 0 hides the impact and does not change holds.
- Cost: about 20 shader values a frame, only while an impact shows, and one more pass over the foes. GPU time was not measured.

## Fixed after the audit (author's note, not re-audited)
H1: rest, crowd and hold are booked at the tick of the blow (`HitImpact.book`), drawing only shows them; tested with one machine dropping two pictures of three.
H2: ears let go as soon as the rise is over; tested. M1: everyone within 14 m is kept clear of the ink, 13 at most, nearest first.
M2: without `refined` the ears are part of the skull's mesh again. M3: the burst shows nothing when nobody is in reach. L5, L6 fixed.
Open: L1 (ink stands still while paused), L2 (camera thread), L3 (the game runs Forward+ only), L4.
