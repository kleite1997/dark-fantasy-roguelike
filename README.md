# Dark Fantasy Roguelike (working title)

A dark fantasy tactical action roguelike RPG in 2.5D, with a gameplay-earned summoning system, built in Godot 4.7.

- Start here: [`CLAUDE.md`](CLAUDE.md) (project constitution) and [`STATE.md`](STATE.md) (where work stands).
- Design, narrative, art and audio bibles live in [`docs/`](docs/).
- The Godot project is in [`game/`](game/). Open `game/project.godot` with Godot 4.7.x.

All player-facing content is in English.

## Play the M1 Combat Lab

- Windows build: run `DarkFantasyLab.exe` (no install). Or from source: `godot --path game` (Godot 4.7.2).
- One test fight, five combat variants: F5 A Tactical Pause, F6 B Time Dilation, F7 C Plan & Clash,
  F8 D Live Command, F9 E Anchors. O toggles the Omen layer (F). F2 restarts. Start in one with `-- --mode=C`.
- Controls: WASD move, LMB/J light, RMB/K heavy, Space dodge, F special, R Resonance (Ashbrand), 1/2/3 swap,
  Q/E camera, F3 debug. Each variant's own controls are shown at the top of the screen.
- Each fight appends one line of telemetry to `%APPDATA%/Godot/app_userdata/Dark Fantasy Tactical Roguelike/lab_telemetry.jsonl`.
- Design and evaluation sheet: `docs/design/combat-variants.md`.

## Run the M0 proof of concept

1. Install [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) (standard build, not .NET).
2. Run `godot --path game res://scenes/main.tscn` (the main scene is now the Combat Lab).
3. Controls: WASD move, left click or J attack, Space dodge, Tab tactical mode (click a cyan cell to order a move), Q/E rotate camera, F3 debug overlay.
4. Performance scene (8 characters): `godot --path game -- --perf`. Watch the FPS in the F3 overlay.
   Add `--sprite=a` to use option A (live 2D scene through a SubViewport) instead of option B (baked frames),
   or `--sprite=rig` for option A with a Godot-native Skeleton2D rig.
5. Automated check: `python tools/check_poc.py --godot <path-to-godot> --render`.
