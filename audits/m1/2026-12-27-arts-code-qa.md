# Arts system: independent code audit (T2)

- Target: ADR 0015, `game/src/vale/arts/`, `game/data/vale/arts/`, edits in `vale_lab.gd`, `vale_sound.gd`, the two rigs; HEAD `8638e5c`, branch `claude/project-thread-spz2j8`.
- Reviewer: `qa-engineer`. Run on 2026-12-28 (the file name carries the date asked for). Nothing was fixed.

## What was run
All from `game/` with `~/tools/godot --headless --path .`. Probes are in `tests/tmp/` (git-excluded): `qa_a` to `qa_d`.

| Check | Result |
| --- | --- |
| `res://tests/run_tests.tscn -- --only=arts` | 82 passed, 0 failed |
| `... -- --only=wall,reeve` | 72 passed, 0 failed |
| `qa_d`: all 12 art bodies, broken off every 5th tick by a small, big or deadly hit, dodge, heal, jump, bell, nightfall or dawn, third, light, heavy, the Last Rite, and the Pact (1859 cases) | no stuck `action`, `doing` or `chain`; body always fits the hour; the next light blow is the ordinary one |
| `qa_b`: random commands in the Vale with nights, bells and ultimates, 5 seeds x 5000 ticks, twice each; 3 more seeds x 4000 | same end state each time; never inside stone; `doing.tick` always equals `action_t`; chain never above 3 |
| `qa_b`: `ReeveSim` against `ArtsSim` with nothing learnt, 4 seeds x 4000 ticks, no art keys | same state and event count on every tick |
| `qa_b`: same run with and without `ArtsView`, 1500 ticks | same end state |
| `qa_c`: mashing arts against one foe with endless life, 90 s, each kind, day and night | broken 0 to 49 % of the time, longest time without acting 301 ticks; no art loop or permanent stagger |

## Findings
Confirmed by running unless marked "read".

| # | Severity | Finding and reproduction | Suggested fix |
| --- | --- | --- | --- |
| 1 | high | **A damaged `arts` part loses the whole save.** `arts_sim.gd:303` hands any value to a typed `Dictionary`. With `"arts": null`, `"x"` or `[]`, `recall` aborts before `super(d)`: a save with 777 embers opens with 0, as a new world. `vale_lab.gd` goes on keeping, so the next save would overwrite the good one (read). | Call `super(d)` first; pass `arts` on only if it `is Dictionary`. |
| 2 | high | **Earthbreaker grade 2 (60 embers) does nothing.** "Whoever the iron itself hits is thrown up": the foe's highest point is 0.00 m at both grades, and it ends in the same place with the same life. `lift` goes into `f.push.y`, but `ValeSim._walk` moves by `travel`, which ignores y, and then pulls y to the ground; the view flattens the push too (`hero_view.gd:184`). `lift` in `abyssal_rise` and `beast_strike` is equally empty. Breaks rule 4 of the ADR. | Make lift real in the rules (height and landing), or give the grade something else. Test it by the foe's height. |
| 3 | medium | **Headsman's Reap is not a circle.** Text: "A full circle of iron ... takes everyone who stands around him"; grade 1: "whoever is around him". The blow runs from -90 to 90 degrees (`headsmans_reap.tres`). Foes 2.2 m away at 120, 150 and 180 degrees are never hit; nor is one exactly at his left, because the step takes him past it first. | Say "half circle" and "before him", or widen the blow and the body together. |
| 4 | medium | **"Small blows" means one foe's blow.** Verdict `bears = 16`, charge `bears = 14`; the only blow below that is the cur's (13). The husk's claw (17), the smallest blow of the commonest foe, breaks both off. Charge grade 2 costs 60 embers for this. Earthbreaker (18) does hold. | `bears` 18 for both, or say so in the text. |
| 5 | medium | **`ArtKit.recall` believes too much** (`art_kit.gd:102-114`). Grade 0, -5, `"abc"` and 1e300 all become grade 1, so an unknown art is learnt and unlearning pays embers for it. `iron_verdict` without its need `guard_piercer` is accepted; the one-crest rule is not checked (read). Lists or null inside `known` or `worn` raise script errors and drop the rest of the kit. | Check types; skip grades below 1; drop arts whose needs are missing and second crests. |
| 6 | medium | **Headsman's Sentence misses who called for it.** "A last fall across all of them", but `broken_within(4.6)` counts all round and the blow covers -55 to 85 degrees. Two broken foes behind him open it and take 0 damage. | Count only those the blow can reach. |
| 7 | low | **Beast's Charge does stop for what is in the way.** Text: "It does not slow for what is in the way; only stone does that." Foe 6 m ahead: it halts and strikes after 5.3 m. | Change the text. |
| 8 | low | **`gap_ahead` and `broken_within` ignore height** (`arts_sim.gd:210,219`). A foe 5 m above ends the charge in a blow that cannot reach it. | Skip who is more than 2.8 m up or down. |
| 9 | low | **He can jump in the middle of an art.** Jump at tick 36 of Earthbreaker: the iron "hits the ground" with him 1.8 m up, and it counts. `on_ground` is only asked at the start. His old blows allow the jump too. | Drop `jump` while an art with `on_ground` runs. |
| 10 | low | **The shock dies with him, its picture does not.** A hit at tick 54 stops the ring for the rules (a foe 7.3 m ahead is hit without it, not with it); `ArtsView._rings` runs on (read). Rings also advance once per drawn frame, so they lag below 60 fps (read; view only). | Let the ring live on its own in the rules, or end it in the view; advance it by ticks of the sim. |
| 11 | low | **Keys 1 to 3 with no art eat a buffered blow.** Light at 2 and 10, `art1` at 12: one blow instead of two (`arts_sim.gd:29`). This is the normal game today. | Set `_want` only if that button holds an art. |

## Tests missing
Lift, foes behind the reap, `bears` against real foe damage, a wrong type in `arts`, grade 0, broken foes behind him. The present tests pass with findings 1 to 6 in place.

## Against the acceptance criteria
| Criterion | |
| --- | --- |
| 1 stone | pass |
| 2 no loops | pass, by a crude bot |
| 3 saves | old ones pass; **hostile ones fail** (1, 5) |
| 4 deterministic, no view | pass |
| 5 no stuck state | pass; camera by reading only |
| 6 old moves unchanged | pass, except finding 11 |
| 7 text is true | **fail** (2, 3, 4, 6, 7) |

## Not checked
Pictures, motion and sound by eye or ear; the lab with a real save file; replays; the full suite and `body_audit` (run by the author, not here); balance. The bot scored lower with arts than with the old blows, but it presses blindly, so this says nothing about a player. Bell cases in the first ticks of some arts did not reach the bell (he was still landing or had run off); the later ticks did.

## Verdict
**Pass with fixes.** 1 to 6 before arts can be learnt in the normal game; 1 and 11 before the merge, since both reach the game as it is now.

## What was done about it (author, 2026-12-28)
All eleven were fixed; `_audited` in `tests/arts_test.gd` holds tests for 1, 2, 4, 5, 6, 9 and 11. Not audited again by anyone else.
1, 5: the world is read first, then the arts, with types, grades, needs and crests checked. 2: a foe up to 1.6 in mass is now really thrown
up (`flung`); for walls it counts as standing on the ground. 3: the text says a half circle, and the cut is as wide as the drawn iron (105 degrees
each side). 4: both hold against 18. 6: only those before him count, and the reap turns to the middle of a group. 7: text. 8: height is checked.
9: no jump during an art of the ground. 10: the ring ends with the art and runs on the game's ticks. 11: an empty button does nothing.
