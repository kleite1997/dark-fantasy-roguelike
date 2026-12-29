# Known issues

Open problems that are not fixed yet, most severe first. Remove an entry when it is fixed and verified.

| ID | Severity | Area | Problem | Reproduce (replay file or steps) | Found | Owner |
| --- | --- | --- | --- | --- | --- | --- |
| KI-005 | low | tooling | Hooks not yet run in a live Claude Code session on Windows; Windows export not tested | Run a Claude Code session on the PC | 2026-12-12 | main session |
| KI-006 | low | rendering | Option A viewport textures have no mipmaps, so live sprites alias slightly when the camera is far | `-- --sprite=a` | 2026-12-12 | developer |
| KI-007 | medium | art | Seris art is a vector draft (flat cel shading, simple face/hands), below the Epic Seven/FF bar | `res://scenes/art_lab.tscn` | 2026-12-12 | Art Lab |
| KI-008 | low | art | Back 3/4 view swaps the blade hand (mirrored rig) | Art Lab, walk away from camera | 2026-12-12 | Art Lab |
| KI-009 | low | rendering | Art cards are wide (1000x900 px viewport) and can clip into tall props when hugging them | Art Lab, stand against a pillar | 2026-12-12 | Art Lab |
| KI-010 | medium | anatomy | Beside a wall a hand enters the body for 1 to 4 ticks: Earthbreaker 10 cm (head), the man's light 10 cm, the wolf's light 15 cm (chest). Held at that by `PRESSED` in `room_test.gd` | `run_tests.tscn -- --only=room` | 2026-12-28 | bodies |
| KI-011 | medium | anatomy | Blows run together still cross the body: man 279 limb-ticks of 973 without the solver, wolf 252 of 741; worst an upper arm 19 cm in the chest | `anatomy_audit.tscn -- --only=chain` | 2026-12-28 | bodies |
| KI-012 | low | anatomy | Elbows tremble more in chained blows with the solver: man 33 turns back on himself against 16 | same | 2026-12-28 | bodies |
| KI-013 | medium | combat | Hits are counted with more than 15 cm of air between iron and body (man heavy 24 of 57, Headsman's Reap 17 of 43) | `blow_audit.tscn` | 2026-12-28 | skill tree thread |
| KI-014 | low | ground | On a 38 degree slope a foot that is lifted in a blow passes up to 15 cm through the ground | `ground_audit.tscn -- --on="steep ramp"` | 2026-12-28 | bodies |
| KI-015 | low | combat | The wolf's low leap (0.42 m) is stopped by walls of about 0.9 m and more that the old one (1.25 m) cleared. Follows from the approved leap; on the real map 9 of 1200 leaps against 2 | `leap_audit.gd` | 2026-12-29 | Vale thread |
| KI-016 | low | anatomy | Passages that still jump: the wolf from a run into a leap (a hand 0.54 m), from a turn into a run (head 0.16 m); the man's head up to 0.09 m from a walk or run into a jump | `transition_audit.tscn` | 2026-12-29 | bodies |
