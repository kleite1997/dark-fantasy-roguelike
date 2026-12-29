# ADR 0022: The Last Sin on trial, and what the arts are worth

Status: provisional, 2026-12-29. Waits for Keanu (which way of The Last Sin; the arts' damage after he has played).

## The Last Sin
Keanu asked for a new ultimate in three proposals and a combination, and that the present one stays until he approves another by eye.
- The four ways are played with `-- --sin=a|b|c|d` (a ritual, b predatory, c Vestiges, d the combination). Without it nothing changes; another value is refused with a warning.
- c and d open a **vigil** (`src/vale/arts/vigil.gd`, `rules.json "vigil"`): 4.5 seconds in which he plays the wolf and each stroke leaves a Vestige, five at
  most. The ultimate's button again is the last stroke, and it has them made again where they were made. Unused, they fade and the last stroke is lost.
- A Vestige is a recorded stroke: it follows nobody, strikes only where its iron went, never through stone or on another storey, three times at most on
  one foe, and all of them together do no more than the budget (420), luck and bonuses counted. Stopped before the vigil, resting or dead: nothing of it stays.
- When one is chosen: it becomes `last_sin`, the other three, their poses and the flag go away.

## What the arts are worth
On 2026-12-29 (e152230) the damage of 23 arts was raised by 1.24 to 1.63 times, because they did less than plain blows in the time they take.
Examples: Guard Piercer 38 to 62, Iron Verdict 88 to 118, Headsman's Reap 42 to 62. Bonebreaker went to 75 and back to 55: it is about footing, not blood.
Ultimates did not change. That commit's message claims too much: by `tests/worth.tscn` (1.5 m, first press only, chains not measured) only Earthbreaker
beats the light chain on one foe (128 against 112 a second); Verdict 87 and Piercer 86 stay under 97. They are nearer, and bring posture, reach or numbers besides.
Provisional: bots played it, not people. To take it back: revert the `damage` lines of e152230.

## Audit
`audits/m1/2026-12-29-last-sin-and-combos-code-qa.md`: pass with fixes, all of H1 and M1 to M4 fixed and tested since.
