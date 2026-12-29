# Known issues

Open problems that are not fixed yet, most severe first. Remove an entry when it is fixed and verified.

| ID | Severity | Area | Problem | Reproduce (replay file or steps) | Found | Owner |
| --- | --- | --- | --- | --- | --- | --- |
| KI-005 | low | tooling | Hooks not yet run in a live Claude Code session on Windows; Windows export not tested | Run a Claude Code session on the PC | 2026-12-12 | main session |
| KI-006 | low | rendering | Option A viewport textures have no mipmaps, so live sprites alias slightly when the camera is far | `-- --sprite=a` | 2026-12-12 | developer |
| KI-007 | medium | art | Seris art is a vector draft (flat cel shading, simple face/hands), below the Epic Seven/FF bar | `res://scenes/art_lab.tscn` | 2026-12-12 | Art Lab |
| KI-008 | low | art | Back 3/4 view swaps the blade hand (mirrored rig) | Art Lab, walk away from camera | 2026-12-12 | Art Lab |
| KI-009 | low | rendering | Art cards are wide (1000x900 px viewport) and can clip into tall props when hugging them | Art Lab, stand against a pillar | 2026-12-12 | Art Lab |
| KI-010 | low | animation | Beside a wall a hand touches the body for one tick in the heavy blow: 56 mm (man, chest), 75 mm (wolf, chest); limit elsewhere is 50 mm. In the open: none | `tests/room_test.gd`, `PRESSED` | 2026-12-29 | arts |
