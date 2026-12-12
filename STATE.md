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
Repository scaffold. Evidence: hook scripts gave the expected result on 13 sample inputs.
Not yet validated: Godot project never opened (KI-001).

## Next steps (in dependency order)
1. Keanu merges scaffold PR #1.
2. M0 tooling spikes: Godot 4.7.2 on PC + cloud headless, GdUnit4, gdtoolkit (`docs/tech/tool-verification.md`).
3. M0 rendering spike: isometric lit arena, 4 camera angles; character via ADR 0007 option A vs B; 8-character perf scene.
4. M0 control spike: action move/attack/dodge; pause into Tactical Mode with grid overlay and a move order.
5. M0 pipeline: input replay, screenshot + video capture, debug overlay.
6. M0 exit review (T3) incl. engine test; re-estimate timelines. Then M1 Combat Lab (variants V1-V4).

## Open decisions (need Keanu)
- Whether Godot and Claude Code are installed on Keanu's PC (needed for step 2).
- Character technique (ADR 0007 option A/B/C) and rigging tool, after the M0 spikes.
- Combat variant, after M1 playtests.

## Metrics
First weekly entry due at end of M0 week 1 (`docs/production/metrics.md`).
