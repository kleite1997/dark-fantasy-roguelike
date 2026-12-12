---
paths:
  - "game/**/*.gd"
  - "tests/**/*.gd"
---
# GDScript rules
- Static typing everywhere: typed vars, params and return types (`func hit(dmg: int) -> void`).
- One `class_name` per reusable script; file name in snake_case matches it.
- Gameplay numbers live in `game/data/` resources, not hard-coded in scripts.
- Communicate upward with signals, downward with method calls. No `get_node("../../..")` chains.
- State machines for player/enemy/boss behaviour; one state per script when a state exceeds ~80 lines.
- Every new system gets GdUnit4 tests in `tests/` mirroring `game/src/` paths.
- Combat timing is specified in frames at 60 FPS (startup / active / recovery) and read from data.
- No autoload singletons without an ADR, except: EventBus, SaveService, AudioService.
