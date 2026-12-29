# Impacts in the world: code QA (T2)

Date 2026-12-28. Range `70a83cc..097abaa`. Auditor: `qa-engineer`.

**Verdict: pass with fixes.** No crash, no change to the simulation, holds do not depend on frame rate. H1 and M1 to M6 before merge.

## High
**H1. Three ground blows put their debris inside or behind a wall.** `knights_view.gd:258` (`reaved`, third), `:264` with the loop at `:261` (`hewn`), `:278` with the loop at `:275` (`fell`) place the effect 1.8 to 6 m ahead without asking `stopped_at`. `ArtsView._show_blow` does ask (`arts_view.gd:111`). A piece that starts inside a box is not stopped by it, because `stopped_at` skips a box holding its start.
Repro: 0.9 m from a 2.2 m thick wall, facing it, tell the event, 20 frames.

| Event | Pieces | In the wall | Beyond it | Cracks in or past it |
| --- | --- | --- | --- | --- |
| reaved | 14 | 14 | 0 | 3 of 3 |
| hewn | 43 | 34 | 9 | 5 of 5 |
| fell | 26 | 20 | 6 | 3 of 3 |

The loops of slabs are older than this change; the `stage.ground` calls are new.

## Medium
**M1. Bystanders jump, and one who is striking is drawn up to 0.5 m from where he is.** `hero_view.gd:261-262`. The offset is this tick's velocity times `_ahead`, so it changes at once when he stops, starts or turns. Only `windup` is exempt; in `strike` the windup is already 0 and the lunge is fast.
Bot against 5 to 8 foes, 3000 ticks, day and night, 3544 frames at 60 fps: 397 jumps over 0.10 m that the simulation did not make (worst 0.61 m), 39 `strike` frames displaced (worst 0.50 m), and 0.43 m of snap when a windup begins. Fix: keep an offset per foe and ease it; exempt `strike`.

**M2. Pause, map, bell and death push everyone ahead and leave them there.** `hero_view.gd:86, 241`. `_still` grows whenever `sim.t` stands still, not only in a hold. Repro: do not step for 1 s; a foe walking at 3.6 m/s is drawn 0.50 m off until play resumes. `sim.t` does not advance in `rest` or `dead`.

**M3. Drops, sparks, chips and cracks fall through terraces and steps.** `impact_spray.gd:123` and `impact_stage.gd:123, 148` use `height()`/`grounded()`, the bare ground, not `floor_at()`. Repro: on a terrace 1.9 m above the ground, one wound and one `ground()`: after 1 s all 38 pieces over it are inside it, and the cracks lie 1.9 m under his feet. The old cubes also used `height()`; stains and cracks are new.

**M4. Coloured motes became brown dust for the Reeve.** `knights_view.gd:191-197` ignores `tone`. `healed`, `woke`, `recovered`, `travelled` lose their teal motes (14 brown puffs, the ring stays); `dropped` has no ring, so 10 brown puffs is all it shows; `fed`, `mauled` and `clawed` lose their red. Repro: tell each event and read `spray.bits[DUST]`: every tone is `453e3b`.

**M5. The howl of the approved change is not as before.** Rings, cubes, slabs and embers are the same. `_impact_at(.., LAST)` (`pierced_view.gd:229`) goes through the new `HitImpact`: ink 0.87 to 0.48, width 1.30 to 0.75, length 0.62 to 0.48 s, and the strokes are gone from the shader. Found by reading, not by comparing pictures. Keep the old numbers for it, or have it approved again.

**M6. Dust goes through walls.** `impact_spray.gd:81, 121` leave DUST out of both checks. Repro: level 5 `earthbreaker` 0.6 m before a wall: 7 of 19 puffs in the wall after 1 s, up to 1.15 m deep. None was under the ground there. The test does not look at dust (`impact_test.gd:148`).

## Low
- **L1. A second hit throws the first wound back.** `hero_view.gd:301` makes a new `Jerk` with a new `from`; `carried` (`:78`) is then measured from there. Repro: hit, carry 1.44 m, hit again 13 ticks later: the living first wound jumps 1.44 m back.
- **L2. `_settle` is never reset** (`hero_view.gd:73, 215`). After a light blow, however long ago, a 0.9 shake (howl, boss) lasts 17 frames instead of 25.
- **L3. Follow-up arts miss their profile.** `hero_view.gd:211` looks up the id of the part, not of the root. `abyssal_rise`, `abyssal_fall`, `headsmans_return`, `headsmans_sentence` and `beast_strike` get the plain table. `beast_charge` itself has no blow, so its profile is never used by one; `pointed` is never asked for either. The test only checks that the names exist.
- **L4. Struck while winding up, he is drawn off his place**: husk 0.08 m for 5 frames, bearer 0.02 m, in a direct probe; 0.11 m at worst in the bot fight. Small, but the rule says never.
- **L5. Struck while drawn ahead, he is held at the drawn place**, not where the game has him (`:299`): 0.43 m in a forced case with the largest `_ahead`. The wound is laid at the real place, so it floats beside him.
- **L6. `ground()` ignores `Comfort.impact`** (`impact_stage.gd:122`); `wound()` keeps 40 % at 0. Light and picture are properly off. Say whether this is meant.
- **L7. `arts_show` `plain`** ("the motion alone") does not hide `stage`.

## Tests that do not fail when they should
Each line was broken in a private copy, then `--only=impact,sync` was run. These stayed green (60 of 60):
- no wake at all; no wounds opened; every wound laid on the hero instead of the struck
- a wound that does not follow its bearer; `hang` set to 0
- `_landed` adding a tick to the hold when `_still > 0`, a value that belongs to drawing

So the requirement "starts at the real contact and follows the weapon" has no test. The `sync` mark test reads the picture's place, which `_open_wounds` returns, not the wound's.
Eight others were caught: walls, ground, windup, contact lerp, both pools, lamp with flashes off, never coming back.

## What was run
| Command or probe | Result |
| --- | --- |
| `run_tests.tscn -- --only=impact,sync,arts,reeve` | 197 passed, 0 failed |
| `run_tests.tscn`, whole | 444 passed, 0 failed |
| Bot fight with arts, 3000 ticks, view told but never drawn, and drawn at 30, 60, 144 fps | same holds (544) and same state every tick, all four |
| `hero_demo.tscn`, 12 heroes with their bot, 1500 frames each, headless | no script errors. Knight, pierced, vigil, gleaner and martyr logged none of the listed events, so I cannot say how much of their fight ran |
| Ultimate, day and night | 6 cuts, 6 slashes; last cut level 5, hold 11, ring, wounds and sparks |
| Wakes at 30, 60, 144 fps | same number of places laid |
| Foe exactly on the hero; `glance` with no direction | no error, nothing non-finite |
| Stage, wake, wound and picture drawn in Forward+ (lavapipe) and in Compatibility | shaders compile, no errors |
| Cost, headless: 4 wounds; `ground`; `stage.draw` average over 30 frames after a level 4 blow; empty | 2.2 to 2.4 ms; 0.5 ms; 1.2 ms; 5 us |

Checked by reading: the terrain is always a `ValeTerrain` under a `HeroView` (`ValeSim._make_terrain`); a rig swap clears the trail; pools are bounded and the mesh is reused.
`broken` told together with `pointed`, `hewn`, `reaved` or an art that hits shows nothing. That filter is older than this change.

The probes ran in a copy under `/tmp/qa`; nothing was added to `game/`.

## Not checked
Frame time on a real GPU, or against `70a83cc` (my comparison run was not valid). How it looks: stills only, no judgement of the art. Respawn and travel in a live run. `Comfort.shake` in the camera (not changed here). Save and load (not touched). Old replay fixtures were not played apart from the test suite; hold lengths changed on purpose, so Vale recordings made before this may play differently.

## Answer (by the author, not re-audited)
Fixed after this report: H1, M1 to M6, L1 to L5, L7. L6: `ground` now follows `Comfort.impact`; 40 % stays on purpose, so that a hit is still seen.
M5: the howl has its old numbers and strokes back; its ink still comes in over 0.045 s. New tests: wake on the iron, wound on the struck and carried, claws, terrace, dust and cracks
at a wall, pause, no leap when a bystander stops. Broken on purpose: no wake, wound on the hero, ground past a wall, bare height, pause; each made a test fail. The carried
wound was not caught at first and its test was made stricter, not broken again. `hang` set to 0 and a hold that depends on drawing were not tried again.
