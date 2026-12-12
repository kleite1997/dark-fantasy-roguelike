# 0004 — Delivery strategy: prototype first, proportional audits, verified dependencies

- Status: accepted (Keanu, 2026-12-12)
- Also records Keanu's approval of: Godot 4.7.2 + typed GDScript, private GitHub, six subagents,
  hybrid cloud/local development, documentation in English, solo + Claude as the base scenario.

## Decision
1. A playable experiment starts immediately, in parallel with pre-production. Milestones: Proof of Concept,
   Prototype, Vertical Slice, Commercial MVP, Full Game (`docs/production/milestones.md`).
2. Audits scale with the task (tiers T0-T3 in `CLAUDE.md`).
3. No tool becomes a required dependency before it is verified (`docs/tech/tool-verification.md`).
4. Timelines are re-estimated with measured velocity after M0 and after M1.
5. Keanu keeps final authority on creative vision and strategic decisions.

## Why
The goal is an excellent game, not documentation about one. Early playable builds expose the real risks
(game feel, animation pipeline, tooling) while they are still cheap to fix.
