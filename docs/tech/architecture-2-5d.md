# 2.5D architecture sketch (to validate in M0)

Owner: `developer`. Status: sketch. Only build what M0/M1 need.

- **World:** Godot 3D scene; terrain from modular meshes or GridMap; orthographic Camera3D at an isometric
  angle with 4 fixed rotations (90 degrees steps).
- **Characters:** CharacterBody3D for movement/collision + a visual node per ADR 0007 option (lit quad with
  baked frames, or SubViewport texture). Facing chosen from movement direction relative to the camera.
- **Tactical layer:** logical grid derived from terrain (cell height, walkable, cover); A* over cells with
  height costs; grid overlay drawn only when tactical UI is active.
- **Action layer:** free movement on navmesh; hitboxes/hurtboxes as Area3D; frame data from `game/data/`.
- **Time control:** one TimeService owning pause/slow-motion so every variant uses the same switch.
- **Party AI:** orders (aggressive / defend / hold / support) mapped to simple state machines; no planner
  until a variant needs one.
- **Resonance:** bond graph + trigger rules in data; one system shared by all variants.
- **Variant switch:** combat rules as swappable strategy objects so V1-V4 share one scene (M1 Combat Lab).
- **Determinism and replay:** fixed 60 Hz tick, seeded RNG, input replay (`visual-validation.md`).
