# ADR 0008: Core autoloads for deterministic play

- Status: accepted (2026-12-12, main session; flagged by the M0 red-team review, finding #14)
- Context: `.claude/rules/gdscript.md` allows autoloads only with an ADR. M0 introduced four.

## Decision
Keep four autoloads, all infrastructure, none holding gameplay state that belongs to a scene:
- `TimeService`: simulation time scale (0 / 0.25 / 1) and the M0 tactical pause. Every combat variant changes
  time through it, never through `Engine.time_scale`, so replays stay deterministic.
- `Rng`: the one seeded random source.
- `Replay`: input sampling per physics frame (record / play / live); gameplay reads it instead of `Input`.
- `Capture`: screenshots, state dump and hash at given frames, for visual and determinism checks.

## Consequences
- Gameplay code depends on `Replay` for input; tests must run as a scene (`res://tests/run_tests.tscn`),
  because `-s` scripts do not load autoloads.
- No new autoload without a new ADR. Combat state lives in `CombatWorld`, not in an autoload.
