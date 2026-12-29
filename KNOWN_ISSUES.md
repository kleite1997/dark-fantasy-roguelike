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
| KI-011 | medium | anatomy | Blows run together still cross the body, with the solver and the way round the ribs: worst man 16 cm (left forearm in the chest when a blow follows a blow), wolf 21 cm (free hand in the chest, five ticks). Beside walls single ticks reach 22 cm (man) and 19 cm (wolf). Blows cut off by a dash: 10 of 38 of the man's pass 10 cm for a tick or more, 34 before 2026-12-29 | `anatomy_audit.tscn -- --only=chain,walls` | 2026-12-29 | bodies |
| KI-018 | low | anatomy | The man turning on the spot: left forearm 16 cm in hips and chest at one tick; the third light blow 14 cm at its start. Better keys were found for the third blow and taken back: they pressed a hand 13 cm into him beside a wall | `anatomy_audit.tscn -- --who=man --only=turn,cut_fall` | 2026-12-29 | bodies |
| KI-012 | low | anatomy | Elbows tremble more in chained blows with the solver: man 33 turns back on himself against 16 | same | 2026-12-28 | bodies |
| KI-014 | low | ground | On a 38 degree slope a foot that is lifted in a blow passes up to 15 cm through the ground | `ground_audit.tscn -- --on="steep ramp"` | 2026-12-28 | bodies |
| KI-015 | low | combat | The wolf's low leap (0.42 m) is stopped by walls of about 0.9 m and more that the old one (1.25 m) cleared. Follows from the approved leap; on the real map 9 of 1200 leaps against 2 | `leap_audit.gd` | 2026-12-29 | Vale thread |
| KI-016 | low | anatomy | Passages that still jump: the wolf from a turn into a run (head 0.16 m); the man's head up to 0.09 m from a walk or run into a jump | `transition_audit.tscn` | 2026-12-29 | bodies |
