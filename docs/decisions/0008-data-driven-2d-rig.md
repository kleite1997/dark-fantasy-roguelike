# 0008 — Characters are data-driven 2D rigs built from layered art

- Status: proposed (Art Lab, 2026-12-12); Keanu to accept after seeing the Art Lab in engine.
- Builds on ADR 0007 (option A, live skeletal in a SubViewport) and ADR 0005 (AI asset gates).

## Decision
Every character is: one canvas per authored view (front 3/4, back 3/4) with one RGBA layer per rig part;
`rig.json` (joints, part z-order per view, skinned meshes, spring chains); `anims.json` (keyframes, events,
weapon form values). `ArtPuppet` builds the Skeleton2D at runtime. No Spine, no editor-only rig files.

## Why
- Tool-agnostic input: hand-painted PSD/Krita layers, AI layer decomposition and the current vector draft all
  feed the same step, so the art source can change without touching code.
- Reviewable diffs, deterministic replays (manual advance + fixed-tick springs), zero licence cost.
- Proven in the Art Lab: 25 bones, 26 parts, 4 spring chains, 8 clips, 4 facings, weapon transformation.

## Costs and risks
- Keyframes are typed as data (no visual editor yet). If authoring speed becomes the bottleneck, add an
  in-editor preview tool or revisit Spine (needs Keanu: licence cost).
- Option A cost: one SubViewport per character; PC FPS with art rigs still to be measured.
