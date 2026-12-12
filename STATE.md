# State

_Last updated: 2026-12-12 by Studio Director (main session)._

## Current milestone
M0 Proof of Concept (2.5D tech), with pre-production in parallel. Vision pivoted to tactical action RPG in 2.5D (ADR 0006). See `docs/production/milestones.md`.

## Approved by Keanu (2026-12-12)
Godot 4.7.2 + typed GDScript, private GitHub, six subagents, hybrid cloud/local, docs in English,
solo + Claude base scenario (ADR 0004); anime character art with hybrid skeletal + hand-drawn cut-ins
(ADR 0003); AI final assets allowed behind gates (ADR 0005); 2.5D vision with combat as hypotheses
(ADR 0006); 2.5D art pipeline direction, technique chosen after M0 spikes (ADR 0007).

## Last validated checkpoint
M0 first playable slice (branch `m0/poc`): isometric lit arena with heights and holes, option B placeholder
character (move, attack, dodge, climb), training dummies, 4 camera angles, Tactical Mode with grid overlay
and move orders, input replay, debug overlay, screenshot and video capture.
Evidence (cloud, 2026-12-12): `python tools/check_poc.py --render` passed (14 tests, replay hash identical
over 2 runs, 8 screenshots byte-identical). Windows PC (Keanu, 2026-12-12): `--perf` ran at 165 FPS (V-Sync cap, ~6 ms/frame) on an RTX 3060 Ti with 8 characters
and 2 shadowed lights, no errors. The 60 FPS part of the ADR 0007 engine exit test is met. Not yet validated: sorting review, Windows export.

## Next steps (in dependency order)
1. Character technique (ADR 0007 A/B/C) deferred by Keanu (2026-12-12) until real animated art is tested in M1; keep both A and B selectable (`--sprite=a|b`). Performance does not decide it: on his PC A ~1730 FPS, B ~1950 FPS uncapped with 8 characters.
2. Godot native Skeleton2D rig works inside option A (`--sprite=rig`, cloud verified). Next: Keanu checks its FPS on PC; test with real painted art in M1. Spine only if native rigging proves too slow to author and Keanu approves its licence cost.
3. GdUnit4 and gdtoolkit verification (needs install approval).
4. M0 exit review (T3) incl. engine test; re-estimate timelines. Then M1 Combat Lab (variants V1-V4).

## Open decisions (need Keanu)
- Character technique (ADR 0007 option A/B/C) and rigging tool, after the M0 spikes.
- Combat variant, after M1 playtests.

## Metrics
First weekly entry due at end of M0 week 1 (`docs/production/metrics.md`).
