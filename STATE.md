# State

_Last updated: 2026-12-12 by Studio Director (main session)._

## Current milestone
M0 Proof of Concept (starting), with pre-production in parallel. See `docs/production/milestones.md`.

## Approved by Keanu (2026-12-12)
Godot 4.7.2 + typed GDScript, private GitHub, six subagents, hybrid cloud/local, docs in English,
solo + Claude base scenario (ADR 0004); anime character art with hybrid skeletal + hand-drawn cut-ins
(ADR 0003); AI final assets allowed behind gates (ADR 0005).

## Last validated checkpoint
Repository scaffold. Evidence: hook scripts gave the expected result on 13 sample inputs.
Not yet validated: Godot project never opened (KI-001).

## Next steps (in dependency order)
1. Keanu merges scaffold PR #1.
2. M0 tooling spikes: Godot 4.7.2 on PC + cloud headless, GdUnit4, gdtoolkit (`docs/tech/tool-verification.md`).
3. M0 core: grey room, placeholder character with skeletal animation (Spine vs Godot native spike), move/attack/dodge.
4. M0 pipeline: input replay, screenshot + video capture, debug overlay (`docs/tech/visual-validation.md`).
5. In parallel (docs, just in time): VISION/PILLARS v1 with Keanu; reference study from `research/`.
6. M0 exit review (T3) and first re-estimate of timelines with measured velocity.

## Open decisions (need Keanu)
- Whether Godot and Claude Code are installed on Keanu's PC (needed for step 2).
- Character rigging tool: Spine Professional (USD 379) vs Godot native, after the spike.

## Metrics
First weekly entry due at end of M0 week 1 (`docs/production/metrics.md`).
