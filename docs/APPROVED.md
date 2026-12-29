# Approved by Keanu

What he has seen or decided, so that nobody changes it by accident. To change a row: ask him, show both versions, then edit the row.
`Held by`: a suite of `run_tests` fails when the thing breaks. A tool marked (prints) only measures and always ends well, so somebody has
to read it. "Eye" means only a person can tell: show a film of before and after.
Compiled 2026-12-29 from project memory, which holds the links to his messages. Newest wins.

## Bodies and movement
| What | Reference | Held by |
| --- | --- | --- |
| Looks of the man and the Wolf, from his two model sheets | in the game | eye |
| Transformation, its camera timing included | in the game | eye |
| Walks (the man's is walk C), idles, gallop, head steady | commit `2f27f05` | suite `skeleton`, eye |
| Planted feet of the first six skills: the standard for every later animation. Those six are not rebuilt | commit `1dc3b20` | `ground_audit`; `pose_audit` (prints) |
| Turns shared along the body, lean 13 to 16 degrees | joint branch | `turn_audit` (prints) |
| The Wolf's leap is variant B, Investida Predatoria: low, no chasing the prey in the air. A and C stay behind `--leap=a\|c` | joint branch | suite `reeve`; `leap_audit`, `hurdle_audit` (print) |
| The Hunter masters the violence; the Wolf is mastered by it. The Wolf on two legs when slow or fighting, on four when running | | eye |

## Combat
| What | Reference | Held by |
| --- | --- | --- |
| "Amei a jogabilidade e os mobs": the feel of the fights and the first enemies | joint branch | eye |
| Damage only where the weapon passes; the step may grow by 15 % at most; subtle help, no homing | ADR 0018 | `blow_audit` (prints) |
| Guard Piercer reaches about 4.6 m | ADR 0018 | `blow_audit` (prints) |
| Parry with the pole, own button; window 10 ticks for now | ADR 0016 | suite `guard` |
| Beast's Charge ends in a claw leap; Iron Verdict is vertical and breaks posture; both hit in a line | joint branch | suite `arts`, eye |
| World stops of 1, 3, 4, 6 and 9 ticks, configurable; no whole-screen flashes | `data/vale/impacts.json` | suite `impact` |
| Enemies fight as a group, never in a queue; looks of the lid bearer and the nail thrower | ADR 0020, 0021 | suite `minds`, eye |
| Death leaves the loot where he fell; the world stays | `data/vale/rules.json` | suite `vale` |
| Day and night | joint branch | eye |

## Story
| What | Reference |
| --- | --- |
| Chronology C01 to C27 is canon and is never rewritten | `docs/narrative/timeline.md` (PR 21) |
| Laws L1 to L4 and the four endings | `docs/narrative/canon/laws.md`, `endings.md` (PR 21) |
| Aurel: no amnesia, no chosen one. No humanity meter, no penalty for playing the Wolf | `docs/narrative/README.md` (PR 21) |
| Lasting consequences come from decisions, never from the number of deaths | ADR 0023 (PR 21) |
| The whole script of the prologue with Vester | `docs/narrative/prologue-script.md` (PR 21) |

## Waiting for his eyes: stays apart from the game until he says yes
- The Last Sin as "The Broken Second". None of the four earlier variants was approved; the one in the game stays.
- The playable prologue.
- The higher damage of the ordinary skills (25 to 60 %): provisional, he asked for a comparison skill by skill.
