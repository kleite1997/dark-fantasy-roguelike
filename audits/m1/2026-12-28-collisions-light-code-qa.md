# T2 code audit: collisions (phase 4) and light (phase 5)

2026-12-28, qa-engineer, independent. Commits f638545, 3c129ef, 87c061e as merged in HEAD 6c3c66d. All probes and mutations
ran in copies under /tmp/qa; nothing in the tree was changed but this file. Headless only.

## Verdict: PASS WITH FIXES

No crossing, no teleport and no trap was found at any place he was put in the real Vale, and replays are stable. But the crack
rule can hold him for good if he ever starts inside a crack, and the audit that stands behind "0 faults" passes when it is broken.

## Findings

**M1 (medium, latent). The crack rule remembers a place that is not free, and then holds him there for ever.**
`game/src/vale/vale_sim.gd:485-493`. When he does not fit, cannot be pushed out and `_sound` is far (or INF), line 493 still
does `_sound = pos`. From the next tick that bad place is within 1.5 m, so he is returned to it every tick.
Repro: YardSim, `stand("slot")`, set `pos` to the middle of the slot at y 0, then 200 ticks in each of 8 directions with
jumps, and once with dashes: he moves 0.10 m at most. With the new rules off he leaves in all 9 cases (13 to 22 m).
What could lead there is any placement: bell, waking, load, script. All 7 bells of the Vale are free on seeds 5, 7, 11 and 1234,
so it was not reached in play. Fix: write `_sound` only when he fits; forget it in `_stand_at`.

**M2 (medium). `yard_audit` can pass without testing anything.** `game/tests/yard_audit.gd:35-55`.
- A script error inside `_throw` returns an empty Dictionary, which counts as no faults. Mutation: call a method on null at its
  top. Result: 176 SCRIPT ERRORs, "176 runs, 0 faults", exit 0.
- `--only=typo` gives "0 runs, 0 faults", exit 0.
- It never checks that the move it asked for began. (I checked at the pillar: all 9 commands start something in both bodies. The
  wolf's heavy only gives his plain claws, because nobody is there to leap at: leap, maul and hew are never thrown at stone.)
- It is not in `tools/check_poc.py`, so nothing runs it by itself.
Fix: count completed throws and fail if they are not the number expected; fail on an unknown station; add foes for leap/maul/hew.

**M3 (medium, older than these commits). `check_poc` stays green when a test stops on a script error.** `tools/check_poc.py:44-49`.
Mutation: null call at the top of `WallTest._tight`. The suite says "460 passed, 0 failed" (465 before), exit 0, one SCRIPT ERROR.
With a stand-in for godot that prints this, check_poc ends "ALL CHECKS PASSED". The replays already look for "SCRIPT ERROR"; the
two suites do not. The new way of reading the last line is sound: see "What holds".

**M4 (medium for a tool that is trusted). F3 does not draw the real volume of several blows.** `game/src/vale/wall_sight.gd:76-111`.
- Reach from the tree or relics is left out, for blows and for arts (sweeps and thrusts). With Long Haft (+15%) the man's light
  hurts to 4.1 m and F3 draws 3.6; Iron Verdict 4.1 against 3.5; Abyssal Fury 4.3 against 3.7.
- Any other action falls to the `elif` and is drawn as a light blow: the chain (hurt someone 8.4 m away, drawn as a 3.6 m arc);
  the wolf's hew (by the code a strip 6.2 m by 3 m, drawn as an arc); by reading also brace, leap, maul and the ultimate.
- The wolf's third fork blow counts 80 degrees (`reeve_sim.gd`, `_reap`); F3 draws 190.
- The dead's slams have no `arc`, so F3 draws nothing for them; `sim.zones` is never read. Their strikes reach 0.35 m further than
  drawn (`vale_sim.gd`, "strike"), and stay red after they have landed.
Without the bonus, light blows and the arts measured agree with F3 to 0.1 m.

**L1 (low). In a crack he hangs in the air, below the lip.** `vale_sim.gd:488-491`. `_sound` may be a place in mid fall, and
`on_ground` is set true there. Repro: two walls 3 m high, 0.60 or 0.64 m apart, drop him from 1 m above: he rests at y 2.40 with the
floor at 0, `on_ground` true, and can walk out in only 3 (0.60) or 1 (0.64) of 8 directions; a jump leaves him there. With the
rules off he falls to the floor and walks out in 6 of 8. The yard's slot does the same (y 0.49), and yard_audit does not count it.

**L2 (low, older). A dash moved him 1.58 m in one tick** at (-82.2, 73.5), seed 5, in both old and new code. Not a fault of these
commits; it is over the audit's own limit of 1.3 m.

**L3 (low). `_on_layer` is set once** (`vale_view.gd:82-88`): a body node made after the first frame gets no edge light. Nothing in the
Reeve's view does this in 480 ticks; `toll_view.gd:92` (an old demo) makes nodes with the hero shader later.

**L4 (low). `--yard` ignores `--seed`** (`vale_lab.gd:102`).

## What holds

- **Crossing and teleport:** 4066 random throws of 160 ticks beside real stones of the Vale, half of them from the air: 0 ticks in
  stone, 0 crossings, 0 trapped. The crack rule never fired there, nor when he was dropped over each of the 444 ground points that
  `push_out` cannot leave. So today it matters only in the yard's slot, and these runs do not prove the rule itself.
- **Stale memory:** put on the other side of a thin wall 1.45 m from `_sound`, he was pushed out on his own side, not carried back.
  The rule needs a failed push-out and 1.5 m; both at once across a wall was not produced.
- **yard_audit does catch faults:** `_step_clear` rule off: 78 faults at the slot. Both rules off: 78 (one is `ends`). `_make_room`
  emptied: 3 at the thick wall, 1 at the wedge. World frozen: 48 at the closet, 49 at the passage. `wall_test` also fails with both
  rules off, at the slot only.
- **Wolf jitter** when leaning on stone (43 of 180 ticks go back) is the same with the rules off; at the slot it is better (17, was 61).
- **Replay:** `_sound` follows from the ticks alone. It is not in `state_string` or the save, and need not be.
- **check_poc** fails on: failed tests, "10 failed" with exit 0, a crash before the result, a crash after it (stand-in for godot).
- **F3 off** costs 0.8 us a frame; walls 304 us, walls and blows 365 us (headless CPU).
- **Edge light** reaches foes, hero plates and his cloth, and no ground, wall, grass or effect. One other node is on the layer: the
  shadow quad of the old sprite, whose `SHADOW_LAYER` is the same bit (1 << 9); that sprite is hidden in the Vale.

## What was run

- `godot --headless --path game --script res://tests/yard_audit.gd`: 3872 runs, 0 faults, exit 0, 3 min 27 s.
- `godot --headless --path game res://tests/run_tests.tscn`: 465 passed, 0 failed, exit 0.
- `python3 tools/check_poc.py --godot ...`: ALL CHECKS PASSED (suites 465 and 19; M0, six lab, horde and Vale replays, each twice).
- The mutations above; own probes for random throws, cracks, drops, F3 reach, light layers.

## What was not run

- Anything rendered: how the edge light looks, F3 on screen, `--mask`, `contrast.py` (read only), GPU cost of the new `light()`.
- Death, waking and bell travel through a crack, knockback into one, and a change of body inside one: read, not thrown. The yard
  audit covers the change of body in front of each station.
- hew, leap, maul, brace and the ultimate against F3 beyond reading the code.

## What was done (author, same day; not audited again)
- M1 fixed: `_sound` is only set where he fits, and set anew at a bell.
- M2 fixed: a throw that breaks off or never begins counts as a fault (`idle`), and 0 runs exit 1. Still 3872 runs, 0 faults. Still true: with no foe there, the leap, maul and hew are not thrown at stone.
- M3 fixed: `check_poc` fails on any SCRIPT ERROR in a suite.
- M4 fixed for the man's thrusts, the fork's blows, hew, chain, arts with reach bonuses, slams and the dead. Not drawn: leap, maul, brace, ultimate; the file says so.
- L1 to L4 left open.
