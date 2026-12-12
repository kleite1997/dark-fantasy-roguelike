# Dark Fantasy Roguelike (working title)

A dark fantasy tactical action roguelike RPG in 2.5D, with a gameplay-earned summoning system, built in Godot 4.7.

- Start here: [`CLAUDE.md`](CLAUDE.md) (project constitution) and [`STATE.md`](STATE.md) (where work stands).
- Design, narrative, art and audio bibles live in [`docs/`](docs/).
- The Godot project is in [`game/`](game/). Open `game/project.godot` with Godot 4.7.x.

All player-facing content is in English.

## Run the M0 proof of concept

1. Install [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) (standard build, not .NET).
2. Open `game/project.godot` and press F5, or run `godot --path game`.
3. Controls: WASD move, left click or J attack, Space dodge, Tab tactical mode (click a cyan cell to order a move), Q/E rotate camera, F3 debug overlay.
4. Performance scene (8 characters): `godot --path game -- --perf`. Watch the FPS in the F3 overlay.
   Add `--sprite=a` to use option A (live 2D scene through a SubViewport) instead of option B (baked frames),
   or `--sprite=rig` for option A with a Godot-native Skeleton2D rig.
5. Automated check: `python tools/check_poc.py --godot <path-to-godot> --render`.
