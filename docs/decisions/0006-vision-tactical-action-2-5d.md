# 0006 — Vision: dark fantasy tactical action roguelike RPG in 2.5D

- Status: accepted as direction (Keanu, 2026-12-12). Combat mechanics are hypotheses, not decisions.
- Supersedes: the "2D action roguelite" framing in the Phase 0 doc and VISION v0.

## Decision
Party-based tactical action RPG with roguelike runs, isometric 3D battlefields, HD anime 2D characters.
The Tactical / Action / Resonance model is the starting hypothesis; at least three integration variants are
built and compared before any is chosen (`docs/design/combat-variants.md`).

## Kept
Roguelike progression, transformable weapons, summoning (gacha) earned only through play, dark fantasy
narrative, build crafting, Godot 4.7.2 (re-validated at M0 exit, see ADR 0007), prototype-first strategy.

## Consequences
- Scope grows (party AI, tactical orders, 3D levels, multi-directional sprites). The PoC must prove
  feasibility before content production starts.
- Combat design becomes the main creative risk; art pipeline stays the main production risk.
