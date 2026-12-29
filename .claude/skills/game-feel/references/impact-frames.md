# Impacts in the Vale: what worked

Read before changing `game/src/vale/impact/`, `heroes/hit_impact.gd`, `data/vale/impacts.json`, a hold, a shake or a blow's
particles. Keanu's brief of 2026-12-28: nothing may look laid over the game. This version still waits for his verdict.

## Who does what
| File | Part |
| --- | --- |
| `data/vale/impacts.json` | every number: a table by strength (1 to 5), then `forms` (man, wolf), then `blows` by art or event. `times` multiplies, `set` replaces, `like` borrows another blow's. Tune here; no code |
| `impact/impact_profile.gd` | reads it: `ImpactProfile.of(strength, wild, blow)`, `.n("jolt")` |
| `impact/impact_stage.gd` | what is in the world: `trail` (wake), `wound`, `ground` (cracks, dust), `glance` (iron on stone), the lamp |
| `impact/impact_ribbons.gd`, `impact_spray.gd` | bands with a birth for each point; sparks, drops, dust, chips, stains, with gravity, walls and floors |
| `heroes/hit_impact.gd` | how strong a blow may show (`book`), how long the world stops, and the little the picture itself does |
| `heroes/hero_view.gd` | when: `_leave_wake`, `_open_wounds`, `_landed`, `_take_it`, bystanders |

## Rules
1. Where: the wake is laid from the places the iron, or each clawed hand, really was, tick by tick. The wound is at the nearest points
   between weapon and body, lies on the body and goes with it. What flies leaves from there, the way the tips were going.
2. The struck hangs on the iron some ticks longer than the world stops, then lets go, bent and turned by the side it came from.
   The world stops for 1, 3, 4, 6, 9 ticks. Bystanders go on, drawn up to 0.15 s ahead with an eased offset, and let the
   game catch up. Never someone winding up or striking: when and where he strikes must be true.
3. The picture: no strokes, no white. It darkens for special and finisher only (at most 0.48), over 0.045 s. Only the
   approved change keeps its old strokes and ink (`howled`, `driven`).
4. Differences: man = crimson single wake, tight sparks, one cut. Wolf = three torn dark red strands, more blood and dust, three
   gouges. A strength is told by hold, hang, shake, length of the wound and what the ground does, not by more light.
5. Real time for the look; fight ticks for rest, crowd and hold. A hold that depends on drawn time breaks replays.
6. Shake decays by its own rate per strength (`settle`). A stronger shake from elsewhere takes its own pace back.
7. Defence (`KnightsView._met`, `ImpactStage.clash`): events `guarded`, `parried`, `guard_broken` with `pos`, `dir`, `id`, `force`. No blood, no wound,
   no dark. Held: sparks up and off, chips of wood, dust from under his feet, felt by `force` (13 light, 28 heavy, 50 special). Parry: one dry fan to the
   side, longest stop, the enemy turned away. Broken: everything goes the way of the blow. Sounds: `tools/vale/sounds.py defence`.
8. The new enemies. `shielded`: profile "shielded" when all who were struck held a lid; splinters and sparks leave from the board, no blood,
   wound or dark (`ImpactStage.board`). `threw`: a short puff at the hand. `nail_ends`: the nail stays in what it met, quivers, cools and sinks
   (`HeroView._draw_spent`, at most 8), with sparks back along its way (`nail_in`). `nail_home`: a returned nail strikes a foe, and he bleeds.
   A foe further than `KnightsView.NEAR` is not bent by the parry of what he threw.
9. A blow ends on wood. `KnightsView._look_for_boards` sees it coming a tick ahead, holds the pole where it touches and lets it spring back; the rules
   of the blow and its length do not change. `HeroView._behind_a_board` cuts the wake there. Both ask `FoeRig.board_of` where the lid is drawn and how
   much of it is left; do not go back to a fixed board before him.
10. Material (`impact/matter.gd`): `met` finds what of the scenery the iron really touches, once for each thing and stroke; `worn` what a foe wears.
   Wood splinters and hardly sparks, metal only sparks, stone sparks and dust, iron on a body fewer drops and more sparks (`impacts.json`, "worn").
   A new prop or foe goes into `matter.gd`, or it is taken for stone or for flesh.

## What failed
- Whole-screen filters, pale outlines, radial strokes, crescents hung in the air at a fixed angle: all read as graphics on glass.
- Particles thrown in a ring from the middle of the enemy: they tell nothing of the blow.
- A pale wake: from the normal camera by day it is not seen, and it is not his colour. Wide enough and crimson.
- A light at full strength on its first frame, at night: +16% of the picture's light in one step. It now rises in 0.04 s.
- `height()` for where things fall: they sink into terraces. Use `floor_at` / `on_top`. Clouds need the wall check too.
- Offsets computed from this tick's velocity: they leap when he stops. Ease them. And do not let a pause count as a hold.
- `ImmediateMesh` for the bands cost twice an `ArrayMesh` built from packed arrays.

## Checks
- `run_tests.tscn -- --only=impact,sync,arts`: profiles, curves, walls and terraces, wake on the iron, wound on the struck, pause, holds
  the same at any draw rate. Break the code on purpose once and see them fail.
- Films: `arts_show.tscn --reel=`, same reel and eye before and after, step 2; `"plain": true` for the motion alone; also a take beside
  a pillar, one with ten enemies, one from the normal camera (`"eye": [-12, -16, 6.2]`), and `--no-flash`.
- Measure light: mean brightness of each frame, largest step between two within a take. Look at the frame that has it.
- To film the whole change use `--stand`: he may walk from two thirds of it on.
