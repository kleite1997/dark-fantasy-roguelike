# 0001 — Engine: Godot 4.7 with typed GDScript

- Status: accepted (Keanu approved, 2026-12-12)
- Context: 2D dark fantasy roguelike, solo or small team, developed mostly by Claude Code agents.

## Decision
Godot 4.7.x (stable 4.7.2 at time of writing), typed GDScript. Godot project lives in `game/`.

## Why
Weighted matrix (Phase 0 doc): Godot 92, Unity 84, Defold 68, GameMaker 67, MonoGame 66.
- Text-based scenes/resources (`.tscn`, `.tres`) and scripts: agents can read, diff and review everything.
- Headless mode for tests and exports in CI/cloud.
- MIT license, no royalties or revenue thresholds.
- Native 2D lights, normal maps, shaders, 2D skeletons.
- GDScript over C#: Godot MCP servers support C# only as text, and no .NET SDK is needed.

## Consequences
- Console ports would need a third-party porting partner (deferred anyway).
- Visual validation must happen on a machine with a display (Keanu's PC); the cloud runs headless only.
