---
paths:
  - "game/**/*.gd"
---
# GDScript rules
- Static typing everywhere: typed vars, params and return types (`func hit(dmg: int) -> void`).
- One `class_name` per reusable script; file name in snake_case matches it.
- Gameplay numbers live in `game/data/` resources, not hard-coded in scripts.
- Communicate upward with signals, downward with method calls. No `get_node("../../..")` chains.
- State machines for player/enemy/boss behaviour; one state per script when a state exceeds ~80 lines.
- Every new system gets a suite in `game/tests/` (our own runner, `run_tests.gd`). A rule Keanu set needs a check that fails when it breaks.
- Every new variable that decides something in the rules goes into `state_string()`, and is cleared on death, rest, load, travel and change of body.
- Rules (`*_sim.gd`) know nothing of the picture: the same ticks give the same state with or without a view.
- Do not deepen the inheritance chain of the hero or the simulation. New behaviour is an object the sim asks, as `Guard` and `FoeMind` are.
- Combat timing is specified in frames at 60 FPS (startup / active / recovery) and read from data.
- No new autoload singleton without an ADR.
