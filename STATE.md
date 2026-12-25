# State

_Last updated: 2026-12-25 by Studio Director (main session)._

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

## M1 Art Lab (branch `claude/project-thread-81pw8h`, 2026-12-12)
Original character Seris Vaun (draft vector art by Claude, not final quality) on a data-driven rig
(`ArtPuppet`, ADR 0008 proposed): 25 bones, skinned cloth, deterministic spring hair/cape, transformable
weapon, 8 clips, 4 facings, VFX; ruined-chapel set. Play: `godot --path game res://scenes/art_lab.tscn`
(`-- --demo` for the showcase); `-- --sprite=art` in combat scenes. Pipeline and AI tool research:
`docs/art/art-lab-pipeline.md`. Cloud verified (tests, contact sheets, screenshots, video); PC FPS not yet.
Next: Keanu plays it and chooses the real-art route (local open models vs illustrator).

## Combat look: small pixel art (branch `claude/project-thread-t2j6rh`, 2026-12-25)
Keanu compared pixel art and low-poly 3D side by side and chose small pixel art (ADR 0012). Seris has 8 clips in four
facings: idle, run, light attack, scythe swing, dodge, hurt, Last Rite, form shift. `tools/art_pipeline/pixel_render.py`
renders them from the 3D model in `lowpoly_model.py`. The low-poly test is in `prototypes/lowpoly_seris/`.
Play: `godot --path game res://scenes/art_lab.tscn -- --pixel=res://assets/characters/seris/pixel/seris_small`
(add `--pixel-demo` for the showcase). Cloud verified (tests, video, software GL). Not yet run on Keanu's PC.
Next: Keanu reviews the clips; then `unit.gd` must send ticks instead of pose numbers so the set can replace the
placeholder striker in the Combat Lab.

## Open decisions (need Keanu)
- Seris geometry: confirm the ChatGPT prompt named no existing game (ADR 0005 gate 3).
- Character technique (ADR 0007 option A/B/C) and rigging tool, after the M0 spikes.
- Combat variant, after M1 playtests.
- Real character art route (Art Lab): local open models (ComfyUI, needs install approval) and/or a paid illustrator.

## Metrics
First weekly entry due at end of M0 week 1 (`docs/production/metrics.md`).
