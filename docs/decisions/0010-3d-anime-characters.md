# 0010 — Playable characters as 3D models with an anime (toon) shader

- Status: accepted as direction (Keanu, 2026-12-14, decision card); technique gated by the test below.
- Update 2026-12-14: gate step 2 NOT passed (TRELLIS v1 model, rigs v1-v3 rejected by Keanu). Paused pending
  a direction decision. Record: `docs/art/production/seris-3d-experiment.md`.
- Supersedes ADR 0007's "HD anime 2D sprites" for playable characters. ADR 0003's anime direction,
  2D illustration for portraits, key art, summons and cut-ins, and ADR 0009 (four facings, which a 3D model
  gives for free) remain.

## Context
The 2D cut-out rig of Seris built from a separately generated parts sheet was rejected ("very bad"): parts
did not match the approved sprite in scale or shape, legs read as tubes, hair volume was lost
(`audits/` and thread record, PR 12). Options offered: in-place layers from the approved sprite, drawn
frames, or a 3D model with a toon shader. Keanu chose 3D.

## Direction
- Each playable character is a rigged 3D model rendered in the isometric scene with a cel/toon shader and
  outline, matching the approved 2D designs (turnaround and sprites are the model sheet).
- Approved 2D art stays canon for design, portraits, expressions and cut-ins.
- Tools stay provider-agnostic; no tool becomes required before it is verified in
  `docs/tech/tool-verification.md`; licences must allow commercial use in the EU (Hunyuan3D does not).

## Gate (Seris first, before any other character)
1. A Seris model from the approved turnaround imports into Godot, with the toon shader, at the game camera.
2. Side by side with the approved sprite R3a, Keanu approves the look at game scale.
3. Only then: rig, retargeted animation test, and production rules for further characters.

## Consequences
- Animation becomes skeletal 3D (retargetable, blendable); four facings no longer cost extra art.
- New risks: AI image-to-3D output for anime characters usually needs cleanup (topology, hair, face,
  baked lighting); a hand-made or cleaned model may be needed for the quality bar.
- `SpriteQuad`/`ArtPuppet` stay for enemies and effects until replaced.
