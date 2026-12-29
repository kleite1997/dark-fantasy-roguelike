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
| KI-015 | low | combat | The wolf's leap at someone is stopped by walls between 0.7 and 1.3 m high and more when it starts close to them (its jump at a gallop gets over 1.8 m). On the real map 106 of 1200 leaps do not bite against 12 with the leap before: prey higher up than it can leap, prey that moved while it was in the air, and in "between" places outside the border of the map, which prove nothing | `leap_audit.gd`, `hurdle_audit.tscn` | 2026-12-29 | leap |
| KI-016 | low | anatomy | Passages that still jump: the wolf from a turn into a run (head 0.16 m); the man's head up to 0.09 m from a walk or run into a jump | `transition_audit.tscn` | 2026-12-29 | bodies |
| KI-019 | low | anatomy | Links that still jump a little: man light into Headsman's Reap (forearm 0.10 m, limit 0.07), heavy into it (0.11 m), Verdict into a dodge (hand 0.14 m); wolf out of Beast's Charge at tick 42 (foot 0.17 m) | `transition_audit.tscn -- --met --from=light,heavy,art2,art3` | 2026-12-29 | arts |
| KI-020 | low | anatomy | The Last Sin on trial: left hand in the upper arm for 34 ticks with the iron raised (way a, 91 mm); palm up to 71 mm off the pole at tick 6; to be mended in the way that is chosen | `anatomy_audit.tscn -- --sin=a --only=last_sin_a` | 2026-12-29 | arts |
