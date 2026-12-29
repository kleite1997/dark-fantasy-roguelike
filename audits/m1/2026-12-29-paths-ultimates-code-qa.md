# QA: three paths, ultimates, iron (T2)

- Date: 2026-12-29. Commit `8ca630d`, compared with `89d5b1b`. Auditor: independent, wrote none of this code.
- **Verdict: PASS WITH FIXES.** 0 critical, 1 high, 6 medium, 9 low. Fix H1 and M1 to M4 before Keanu plays the Curse.
- "Probe": reproduced by a throwaway script. "Reading": not run.

## High
**H1. Last Fragment is used up but the body never changes, if the fatal blow comes through his guard.** `defence/guard.gd:196-207`: `_bleed` triggers `_last_fragment`, which begins the change; the guard then calls `_start(REEL)` or `_start(BLOCK)` over it.
Probe: 2 life, guard held, a Bearer's backhand or a Husk's claw that breaks the guard. He stays a man at 1 life, fragment gone, the five-second debt running. Unguarded, he changes on tick 14.
Fix: after `_bleed`, start neither if an art has begun.

## Medium
**M1. Someone falls and he dies anyway.** `arts_sim.gd:535-540` clears the debt only for sources in `GAUGE`, which lacks the Last Rite and the howl. Probe: the Rite kills a Husk on tick 48, he dies on tick 249. The text: "someone has to fall".

**M2. Parts of an art use default bluntness.** `_enter` (`arts_sim.gd:469`) reads `whet`/`tires` from the part. These files set neither, so 3 blows / 600 ticks (`art.gd:27`) apply:
- `echo_claw`: one claw blunts the Echo for 10 s or 3 other blows. Probe: the second dodge and light gave no claw. The text promises it for five seconds.
- `taken_back_*`: when the hour takes him back, Offensive Metamorphosis goes blunt unused (probe).
- `metamorphosis_man`: 3/600; the man's way costs 5/720 (probe).

**M3. Last Fragment, grade 2, strikes where the stick points, not "at the one who did it".** `arts_sim.gd:438` sets `facing`, then `_enter` aims again by the stick. Probe, struck from behind: stick still, 52 and 60 damage to the striker; stick ahead or right, 180 degrees off, 0 damage.

**M4. "No room for the wolf" repeats five times a second.** `_may_be_taken` (`arts_sim.gd:416`) calls `_fits_here`, which tells it every time. Probe: borrowed man at night in a passage, told 51 times in 660 ticks, each with a sound and a queued note.

**M5. Nothing shows how to choose between the Requiem and the Last Sin.** The second one learnt does not go on Q (probe). `art_page.gd:340` draws no button for an ultimate (probe). Keys 1, 2, 3 switch it, but nothing says so, and the mouse alone cannot.

**M6. The heavy blow wounds after the iron has gone by.** `reeve_sim.gd:344` only asks whether the iron's tick has passed. Probe: it passes ahead on tick 32; someone who comes into reach there on tick 46 is struck on 47. ADR 0018 says "on the tick the iron passes it". `ArtBlow.passed` does this correctly.

## Low
- **L1. Holding Enter buys every grade.** `art_page.gd:87` accepts key repeats. Probe: one press and three repeats took Headsman's Reap to grade 3. "Take all back" returns the embers.
- **L2. One heavy blow can sharpen arts twice** (`arts_sim.gd:529`), since it now lands over several ticks. Probe: hits on ticks 32 and 33 counted 2.
- **L3. The Last Sin checks for room only as it begins.** The change comes 84 ticks later. Probe: 2.30 m on, in a passage, he became the wolf with no room for its shoulders.
- **L4. The Last Sin breaks anyone.** It needs Convergence, whose condition its own blows meet. Probe: the Sexton (mass 40) broken, 714 damage against 545 without. The text says "up to twice his weight". Keanu's choice.
- **L5. Key C (change) is told nowhere**: not in `ValeHud.HELP`, the page or the art's text (search).
- **L6. Guard Piercer, grade 2, "the other art may follow"**: links only to Reap and Verdict, not Dance of Blades (reading).
- **L7. Saves.** An unknown old node makes `refund` fail (`horde_tree.gd:57`): embers grow on every load (probe: 10, 30, 50). A repeated node is refunded each time. Refunding Bitter Cup leaves 5 phials of 4. `last_bell: 99` gives a script error (older code).
- **L8. Death by debt leaves the art running** until he wakes (`_pays`, probe). Resting at a bell clears the debt (probe).
- **L9.** `ArtPage` holds itself through its click lambdas and leaks when freed (verbose run). `state_string()` lacks gauge, bluntness and `knows`, so replay checks miss drift there.

## Held up
- **Gauge:** paid once, at the first blow; never grew during an ultimate (random play).
- **Interruption:** hurt, foe dead, change of body leave him free (suites).
- **Determinism:** 8 random games of 3600 ticks, each run twice, gave identical states. No unseeded randomness found in the rules.
- **Chains:** no endless one found.
- **Page input:** handled keys do not reach the game (reading).
- **Grade texts:** all compared; no further mismatch found. No non-English player text found.
- **Cost of the rules:** 20 foes, median 0.5 to 0.65 ms a tick, worst 1.1 ms.

## What was run
Godot 4.7.2 headless, after `--import`: `res://tests/run_tests.tscn -- --only=`
- `ultimate,page`: 103 passed, 0 failed
- `curse,wild,called`: 152 passed, 0 failed
- `arts,combo,guard`: 222 passed, 0 failed
- `room,reeve,vale`: 141 passed, 0 failed

`page` again, verbose. Probes were in `game/tests/_tmp`, now deleted.

## What was not run
Suites `pierced`, `skeleton`, `wall`, `impact`, `sync`, `ground`, `anatomy`; `check_poc.py`, replays; anything rendered, so looks, sound and drawing cost are not judged; real keyboard, mouse or gamepad in the lab; the bot; balance.

---

## Answer of the author, 2026-12-29

Fixed, with a test each unless marked: H1, M1, M2, M3, M4, M5 (no test), M6, L1 (no test), L2 (no test), L3, L5 (told in the controls list),
L6 (no test of its own), L7, L8 (no test), L9 (no test).
L4: an ultimate's own blows no longer make ready what Convergence asks for. The Last Sin still breaks a boss both bodies had struck
just before it, which is what Convergence says.
Suites run after the fixes: arts, called, combo, curse, ultimate, page, wild, guard, room, wall, ground, anatomy, reeve, vale, impact,
sync, pierced, skeleton: 0 failed.
