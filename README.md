# VAELORN

A dark fantasy action RPG for Windows, built in Godot 4.7. The game itself is on the joint branch named in [`docs/INDEX.md`](docs/INDEX.md);
what is described below is the older tactical prototype, which is what `main` still holds.

- Start here: [`CLAUDE.md`](CLAUDE.md) (how we work) and [`docs/INDEX.md`](docs/INDEX.md) (where things are).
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
