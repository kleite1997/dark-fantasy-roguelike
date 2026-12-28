# Guard and parry: code audit (T2)

Date: 2026-12-28. Auditor: qa-engineer (did not write the code). Target: `4b2cea3`, ADR 0016.
**Verdict: pass with fixes.** Fix H1 before anyone plays it; M1 to M4 before merge or log them in `KNOWN_ISSUES.md`.
No soft-lock, no enemy stuck, no double hit from one blow, no replay divergence was found.

## Findings

### High
**H1. Attacking with the guard button down throws the blow away and still charges for it.** `guard.gd:79`, `:86`.
`Guard.tick` breaks off any wind-up whenever `held or since <= window`. It does not ask whether the press or the attack came first.
So an attack asked for *after* the guard starts, pays, and is cancelled on the next tick.

| Guard held 20 ticks, then | Result |
| --- | --- |
| light | 0 damage, 12 breath gone |
| heavy | 0 damage, 28 breath gone (the same out of a parry and out of a block) |
| art 1 (Guard Piercer) | 0 damage, 16 breath gone, **and the art goes blunt** (541 ticks still to wait) |
| tap guard, light 3 or 6 ticks later, button already up | 0 damage |

Only the shove and riposte, and the chain, work with the button down. Suggested: break off only on the tick of the press, or
only what began before the press; or refuse the attack before it is paid for. No test attacks with the guard held.

### Medium
**M1. Last Breath fails behind a guard.** `arts_sim.gd:172-178`. `_bleed` puts `iframes` back to what they were, which also wipes the
120 the skill gives. Life 5, breath 1, guard up, Warden cut at tick 30, husk at 37: "breath" fires, then dead at 37. The same
without a guard: alive at 1 life. The skill promises "untouchable for 2 seconds". Nothing tests it.

**M2. A guard broken by one of two simultaneous blows is worse than no guard.** `guard.gd:183-192`. The break gives no i-frames, so the
second blow lands in full on the same tick. Two Warden cuts, breath 8: 38.4 life lost guarding, 24 without. ADR says a break costs 0.6 of
the damage; the test only tries one attacker.

**M3. "Drumming does not parry" holds only below 24 ticks.** `guard.gd:39`, `rules.json` `again: 24`. Against one blow at every phase:

| Press again every | parried | blocked | hurt |
| --- | --- | --- | --- |
| 6, 12, 20, 23 ticks | 0 | all | 0 |
| 24 ticks | 10 of 24 | 14 | 0 |
| 25 / 30 ticks | 10 of 25 / 10 of 30 | the rest | 0 |

Letting go and pressing again every 0.4 s gives 42% free parries and a block the rest of the time: strictly better than holding. A failed
press costs nothing. `_drums` only tries a period of 4.

**M4. Block and shove is a loop with no risk against one husk.** `rules.json`: shove poise 40, husk poise 30, so every shove breaks a husk
(105 ticks open, damage x1.5). Bots, no timing or reading of the enemy:

| Bot | Against | Result |
| --- | --- | --- |
| hold only | 1, 2 or 4 husks, 90 s | no life lost, guard never broken |
| block, shove, light while it is broken | 1 husk / 2 husks | dead in 2 s / 5 s, no life lost |
| the same | 4 husks | they die, but he falls to 13 life and breaks three times |
| hold, dodge the ground blows | Warden | dead at 111 s, 0 damage done |
| hold, dodge, shove | Warden / Sexton | dead at 23 s / 18 s |

So the bosses are not looped by these bots; husks are. A balance choice for Keanu, but it makes the parry pointless on the commonest enemy.

### Low
- **L1.** Reeling is not "64 ticks with nothing he can do". Any hit clears it (`vale_sim.gd:715`): broken at 30, a husk at 40 frees him with
  34 i-frames. The ultimate also works out of it (`arts_sim.gd:_command` stops only the jump).
- **L2.** The riposte is lost if a `blockable` or `crushing` blow is parried just after a parryable one: `foe` is overwritten
  (`guard.gd:146`), `opening` is still 42, but the light button gives no riposte although the first husk stands open.
- **L3.** The button kept down does not raise the guard again after a broken guard, or if first pressed while paused. He must let go and press.
  A player holding on will think he is covered.
- **L4.** Let go and pressed again inside one physics tick is lost: `press()` returns while `held` (seen through the real input path).
- **L5.** In the last third of a change of body nothing can hurt him, but a blow on the guard still costs breath and recoil (20.4 for a Warden cut).

## What holds
- **Window through the real input path** (key event, `ValeLab`, `Replay`, sim; headless): exactly 10 consecutive sim ticks parry, the
  eleventh blocks. Matches the ADR's 167 ms. Real screen and hand delay was not measured.
- Released while paused: the guard comes down on resume.
- Nightfall during block, parry, reel, riposte and shove: the change waits (at most 64 ticks), the wolf has no guard, the man gets his hands back.
- Resting at a bell in the middle of a reel, and death: state is cleared.
- Stone: a wall between them stops the blow. `yard_audit --only=closet`: 200 runs, 0 faults.
- Fuzz: 60 fights of 1500 ticks, mixed foes with the Sexton brought below half (61 calls), all commands. No overrun action, no foe left in
  `parried`, no blow met twice in a tick, no breath out of range, nobody left without hands. 15 seeds run twice came out identical.
- Record and replay in the lab: 1500 frames, identical state strings at five checkpoints.
- A parried Warden cut loses its return cut (intended). A blocked one keeps it, 29 ticks after the block.

## Weak tests (`tests/guard_test.gd`)
- `_many`: "5 at once" and "10 at once" really meet 3 and 4 blows; the rest never reach him. The assertion for ten is only "no worse than unguarded".
- `_walls`: never checks that a block or parry happened, so it would pass if nothing touched him.
- `_let_go`: covers the wolf, death, a swing and a dash. Missing: heal, jump, arts, chain, ultimate, bell, real nightfall.
- `yard_audit` prints what the guard met but does not fail when it met nothing.
- No test covers the input in `vale_lab.gd` (polling, pause).

## Ran and did not run
Ran: `godot --headless --path game res://tests/run_tests.tscn -- --only=guard` (43 passed, 0 failed); `--script res://tests/yard_audit.gd -- --only=closet`;
own probes in `/tmp/qa_guard` (`p1` to `p9.gd`, not kept in the repo), all headless.
Did not run: the full suite (the caller reports 516/0), the other yard stations, `pose_audit`, `check_poc.py`, anything rendered (signs, poses,
the opened enemy and sound were only read or not checked), frame time, mouse side buttons, a human playtest.

Seen in passing, not from this change as far as I looked: a husk 5 m from a man who stands still can choose "fall on her" again and again and always land
short (one watched for 700 ticks never touched him).

## Answers (author, same day)

| Finding | Done |
| --- | --- |
| H1 | Fixed: only a press after a blow began gives its wind-up up. Tested with light and heavy. |
| M1 | Fixed and tested: Last Breath keeps its 120 ticks. |
| M2 | Fixed and tested: a broken guard gives the same safe ticks as any wound. |
| M3 | `again` 24 to 40. Pressing to a fixed beat (12 to 56 ticks) parries at most 18 % in the new test. |
| M4 | Shove poise 40 to 20 (two needed for a husk), breath behind a raised guard comes back at 12 % instead of 30 %. The bots were not run again; still a balance choice for Keanu. |
| L1 | The ultimate no longer works out of a reel. A wound still ends it; the ADR says so now. |
| L2, L3, L5 | Fixed. No test of their own. |
| L4 | Left: two presses inside one tick. |
| Tests | `_walls` now demands that a blow was met. The rest of the list stands. |

Full suite after the fixes: 521 passed, 0 failed.
