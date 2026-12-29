# Code QA (T2): rushes, the lid's weight, the candles, the night edge

Date: 2026-12-29. Scope: `8653e5a..b5c72b1`. Auditor: qa-engineer, independent. No game code changed.
**Verdict: pass with fixes.** Nothing critical or high. Three medium findings: M1 and M2 should be fixed, or the ADR corrected, before Keanu judges this.

## Medium

**M1. The dead never take the opening he leaves with his own blow.** `foe_mind.gd:89` (`_is_open`) asks `sim.busy()`, which is only true for
`special`, `dark_shift` and `dark_end` (`horde_sim.gd:154`, no override). It is false during `attack`, `heavy_attack` and arts.
- Evidence: one light and one heavy blow with a husk at 5.5 m gave 0 open ticks and 0 `eager` ticks. Drinking gave 49 and 14. In 48 bot fights of 40 s: 0 `eager` ticks.
- So "may break in when he leaves himself open" (ADR 0021, c9de90c, the comment in `rules.json`) is true only for drinking, as it already was before.
- Fixing it makes fights harder. Measure with `minds_audit` afterwards.

**M2. The lid's shove lost its warning light.** `horde_view.gd:196` multiplies the whole wind-up value by `_lifts`, 0.15 for the shove (`foe_rig.gd:95`).
The shader uses that same value for the eye flare and for the new warm night edge, not only for the arm.
- Evidence: rendered at night with `foe_film`. Husk, mourner and the lid's overhead blow turn clearly orange at the edges and yellow in the eye; the shove does neither.
  The eye multiplier peaks near 1.2 instead of 2.4. The eye flare worked for the shove before this change.
- Glint, voice and body pose remain, so the blow can still be read. Fix: scale the arm apart from `means`.
- The lid and its forearm never take the warm edge in any blow (`custom.a = 0`, `foe_rig.gd:236`).

**M3. Most of `FoeCircle` and the rushes have no test.** In a temporary copy I switched off the lull, the getting away after a blow and the openings, all three together:
`--only=minds` still gave 48 passed, 0 failed. No test names a role, a lull or `eager`, which is how M1 went unseen.

## Low

- **L1. A nail that has already missed still holds others back.** `foe_mind.gd:177` measures distance only, not direction. With a nail 6, 8 or 10 m past him and
  flying away, a husk's blow was refused. It delays, it does not block for good.
- **L2. "Never two within 14 ticks, a nail included" is nearly true.** Between blows at arm's length: 0 of 567 pairs. Nail and blow: 1 of 77 nails.
  The check is made once, as a blow begins, and he can move afterwards. The Sexton is exempt (ADR 0020 says so, 0021 does not).
- **L3. "A place that is not in stone" is a preference.** `foe_circle.gd:132` adds a cost and never refuses. 636 of 16,336 sampled places (3.9 %) did not fit a
  body; part of that is him moving between two looks. Bodies themselves stay out of stone (`crowd_audit`, open ground: 0).
- **L4. The lid is set down when he parries too**: `busy_with_a_blow` (`vale_sim.gd:464`) is true at the start of any action with a later hit tick. Reproduced with `PARRY`.
- **L5. `tread` is sent twice for each step** (`foe_ways.gd:82`): 18 events for 9 steps, because it predicts with the speed before slowing. The 45 ms limit in
  `ValeSound.play` hides it. By reading: it also goes on when a wall stops him, since `walk` advances regardless.
- **L6. With two mourners only the last in the list gets a place** (`foe_circle.gd:33`); the other only strolls. By reading.
- **L7. A fallen lid shakes the camera at any distance** (`foe_rig.gd:262`). By reading.
- **L8. `_drawn_at` (`horde_view.gd:24`) and `_praying` (`vale_sound.gd:30`) are never emptied.** Small, but they grow with every foe that is spawned. By reading.
- **L9. A test that adds nothing:** `held` in `minds_test._weight` checks `brace < 60`, and `brace` is 34 in the data.
- **L10. Records.** `STATE.md` does not mention ADR 0021. The figures in b5c72b1 (82.7 to 86.9 %, 26.6 to 26.7) have no script or output in the repository, so I could not check them.

## Checked and found right

- **Old enemies:** old and new `rules.json` compared key by key. In `foes` only the mourner's nail changed (56 to 74 ticks). Life, damage and blows are the same.
- **Determinism:** the same 30 s night fight against ten gave the same state at 18 checkpoints, twice without a view and once with `KnightsView` drawn. New chance uses `sim.rng`; the view has its own.
- **Stale ids:** `FoeRig.bodies` was empty once all ten were dead; no freed-node error in that run.
- **Stuck foes:** no kind stood still for good. A few cases of under 0.4 m in 5 s, mostly bearers and mourners.
- **The warm edge before a blow**, which b5c72b1 calls unconfirmed, is visible on husk, mourner and overhead lid (OpenGL fallback, close camera).
- **The shorter hunt strides** are covered: without `gathers_in`, `wild: the hunt rakes the first, then the other` fails.

## Cost

| `crowd_audit --place=open`, ten foes | 8653e5a | b5c72b1 |
| --- | --- | --- |
| day, microseconds a tick: mean / worst | 450 / 2044 | 541 / 1884 |
| night | 400 / 1598 | 423 / 1850 |

`FoeRig.draw` with two lids and four mourners: middle 203, 99th percentile 346, worst 533 microseconds a picture (script side only).
The new `performance-profiling` skill asks for under 1 ms a tick, worst case included. Neither version meets that here. Other work was running on the machine, so read the worst values loosely.

## Run in this session

From `game/`, Godot 4.7.2: `run_tests.tscn -- --only=minds` 48/0; `--only=vale,wall` 89/0; `--only=arts` 138/0. `crowd_audit` on both versions.
`foe_film` for lid, husk and mourner at night. Own probes, kept outside the repository in `/tmp/qa`.

## Not verified

- The full suite (1073/0 on 709c004 is the author's figure), `check_poc.py`, replays, `regress_audit`, `yard_audit`, `body_audit`, `minds_audit`.
- Forward+: Vulkan is missing here, so pictures came from the OpenGL fallback. Nothing ran on Windows or a real card; no GPU cost or frame rate.
- The night edge from the game's own camera, the new sounds by ear, and the Sexton's fight.
- Fights were played by a bot that never drank, not by a person.
