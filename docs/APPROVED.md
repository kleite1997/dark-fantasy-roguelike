# Approved by Keanu

What he has seen or decided, so that nobody changes it by accident. To change a row: ask him, show both versions, then edit the row.
"Since" is the day of his word in 2026. To see a row as he approved it, build its commit: `8848345` is the joint version of 2026-12-29, the first
that holds everything below unless another is named. **"Eye" means no test guards it**: show a film of before and after.
Compiled 2026-12-29 from project memory, which holds the links to his messages. Newest wins.

## Bodies and movement
| What | Since | Commit | Guarded by |
| --- | --- | --- | --- |
| Looks of the man and the Wolf, from his two model sheets | 12-27 | `8848345` | eye |
| Transformation, its camera timing included | 12-27 | `8848345` | eye |
| Walks (the man's is walk C), idles, gallop, steady head | 12-27 | `2f27f05` | eye; suite `skeleton` holds joints, stretch and slipping feet in the gallop only |
| Planted feet of the first six skills: the standard for every later animation. Those six are not rebuilt | 12-28 | `1dc3b20` | eye; `ground_audit` and `pose_audit`, compared row by row |
| Turns shared along the body, lean 13 to 16 degrees | 12-28 | `8848345` | eye; `turn_audit` prints |
| The Wolf's leap is variant B, Investida Predatoria: low, no chasing prey in the air. A and C stay behind `--leap=a\|c` | 12-29 | `06c174b` | suite `reeve` holds the rules; the look: eye |
| The Hunter masters the violence, the Wolf is mastered by it: on two legs when slow or fighting, on four when running | 12-28 | `8848345` | eye |

## Combat
| What | Since | Commit | Guarded by |
| --- | --- | --- | --- |
| "Amei a jogabilidade e os mobs": the feel of the fights and the first enemies | 12-27 | `8848345` | eye |
| Damage only where the weapon passes; the step may grow by 15 % at most; subtle help, no homing (ADR 0018) | 12-28 | `8848345` | `blow_audit` prints |
| Guard Piercer reaches about 4.6 m | 12-28 | `8848345` | `blow_audit` prints |
| Parry with the pole, own button; window of 10 ticks for now (ADR 0016) | 12-28 | `8848345` | suite `guard` |
| Beast's Charge ends in a claw leap; Iron Verdict is vertical and breaks posture; both hit in a line | 12-28 | `1dc3b20` | suite `arts` holds the order of the Charge; the rest: eye |
| World stops of 1, 3, 4, 6 and 9 ticks, configurable; no whole-screen flashes | 12-28 | `1dc3b20` | nothing: compare `stop` in `data/vale/impacts.json` |
| Enemies fight as a group, never in a queue; looks of the lid bearer and the nail thrower (ADR 0020, 0021) | 12-29 | `8848345` | suite `minds` holds the turns; the rest: eye |
| Death leaves the loot where he fell; the world stays | 12-26 | `8848345` | suite `vale` |
| Day and night | 12-27 | `8848345` | eye |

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
