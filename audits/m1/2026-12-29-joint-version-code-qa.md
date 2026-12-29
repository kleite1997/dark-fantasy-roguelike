# Joint version f993bb7: code QA (T2)

Auditor: qa-engineer, independent. Range `62075b7..f993bb7`, `game/src`, `game/data`, `game/assets`. Date 2026-12-29.
**Verdict: pass with fixes.** Nothing critical. H1 should be fixed before this goes to Keanu; M1 is a claim to correct or numbers to change.

## Findings

### High
**H1. A wolf that is hit while it gathers for a leap at someone jumps anyway, by itself.** Reproduced; new in this range.
`heroes/reeve_sim.gd:215`: the vault is stopped only when `action != ""` or he dashes. A wound clears `action` (`ValeSim._hurt`), so the
vault, still busy, goes on as the plain jump of the gallop.
- Standing, prey 7 m off, hit on tick 1 to 5 after the heavy press, stick at rest: rises 0.66 m. At 62075b7 the same hit: 0.00 m.
- At a gallop, stick let go: rises 0.66 m and goes 6.1 to 6.5 m, no bite.
- Hit on tick 6, the tick its feet leave the ground (before the protection of the flight counts): goes on 4.8 to 5.1 m, no bite.
- Suggested: stop the vault when `action` goes from "leap" to "" before it is in the air, with a test in the `reeve` suite.

### Medium
**M1. e152230's message is not true by the project's own tool.** "Arts of the tree do more than ordinary blows in the time they take."
`worth.tscn` (gap 1.5 m), damage a second on the first foe / on both:

| | light x3 | heavy x3 | arts |
| --- | --- | --- | --- |
| man | 97 / 149 | 118 / 231 | Verdict 87 / 87, Piercer 86 / 86, Dance 40 / 40, Reap 28 / 89 |
| wolf | 112 / 173 | 84 / 168 | Earthbreaker 128 / 165, Charge 97 / 97, Fury 85 / 167, Bonebreaker 72 / 142, Hunt 72 / 72 |

Only Earthbreaker, on one foe, beats the light chain. At 1.0 m the order is the same; at 0.5 m no art of the man beats his heavy chain.
Limit: the tool plays the first press of an art, not its follow-ups, so Dance, Reap and Fury are worth more than shown. Verdict, Piercer and
Bonebreaker are not chains and still fall below. The rise is recorded in no ADR, STATE or issue; `STATE.md:151` still says 88 for a blow now at 118.

**M2. Nothing in the suites holds the rules Keanu set for the leap.** Read. `grep vault|sprung game/tests/*_test.gd` finds nothing.
`vault_audit`, `hurdle_audit`, `leap_audit` and `flow_audit` print and end; they cannot fail. No homing, answering at once, coming down out of
stone, and H1 could all break with every suite green. The same holds for the crack slide of f993bb7, which came without a suite test.

**M3. Leaps at someone miss nine times as often.** Reproduced: `leap_audit --each=150`, 106 of 1200 without a bite, 12 of 1200 at 62075b7. In
stone: 0 and 0. KI-015 says exactly this, at severity low. It is partly the price of not homing; Keanu should know the number.

### Low
- **L1. After landing it still goes for the prey.** `vault.gd` `leaps()`, the part after the flight: turns up to 17 degrees and runs on at least
  at running speed for up to 6 ticks (0.9 to 1.8 m measured). Before take-off it aims ahead of moving prey. Neither is in the air, so not what
  Keanu forbade in words; he should see it and decide.
- **L2. He can hang over a crack until he jumps.** `vale_sim.gd:533-543`. Made-up place only: a lane 0.9 m wide between high walls with a crack of
  0.5 m along its floor (0.7 m if it is 12 m long). He stays 1.4 m above the ground and 2 s of stick move him 0.00 m; a jump frees him, the
  wolf with difficulty (1 to 7 m in 2 s). `_nearest_free` looks 3 m round and gives back the same place. 62075b7 was worse in the long
  cracks (stuck at the bottom, no way out). Not met on the real map in 60 000 random ticks.
- **L3. A steep climb in a blow.** Real map near `rest`, slope about 63 degrees: 0.82 m up a tick for 2 ticks as the wolf strikes. Not the leap's
  code. 282 aimed tries in each version did not repeat it (worst 0.56 m in both), so I cannot say whether it is new.
- **L4. Hidden state.** The vault's state is not in `state_string()`: a replay that parts there is only noticed once the position differs.
- **L5. Loosened limits.** `wild_test.gd:160`: "little blood" for Bonebreaker went from 70 to 110, following its own rise from 40 to 75, on a husk
  of 80 life. `wall_test.gd:151`: 31 to 60 ticks, justified by the longer leap.
- **L6. Undocumented trial.** `--sin=a|b|c|d` is not in STATE or an ADR. A value that is none of these (bare `--sin`) leaves the Last Sin's
  button dead (read, `arts_sim.gd:208`).
- **L7. Small leftovers.** Read: `_lies` and `_kneels` (`arts_view.gd`) keep the ids of foes who die lying down; `rung` is emptied only by
  `vale_lab` and `arts_show`. Ids are never used twice, so neither can show on the wrong foe.

## What was asked

1. **Leap.** No homing: prey standing, or running at 5 m/s sideways or away from the press, take-off or landing (16 cases): its course in the air
   turns 1.7 degrees at most, and prey that runs from take-off is missed. Dash, light and heavy pressed at ticks 2, 5, 10, 20, 27, 32 of a
   jump all begin on that tick; it leaves the ground 5 ticks after the press. Deterministic: two runs of 60 000 ticks, same hash. In
   stone: 0 of 60 000 ticks, 0 of 1200 leaps. Default is `b`; `a`, `c`, `old` only by flag (read). The stick hardly steers in the air (by design).
2. **Cracks.** 64 shapes of gap, both bodies: no hang, no tick in stone, biggest sideways step 0.29 m, against 1.25 to 3.25 m before. f993bb7's
   claim holds there. The exception is L2.
3. **The Last Sin.** Without `--sin` no vigil, no Vestige, none learnable (suite, and the art book lists only `last_sin`). Ultimates' damage: 96
   cases (3 ultimates, 4 kinds of foe, 4 distances, held and free) identical in both versions. Their last blow now also lifts, throws, resets
   the broken time and frightens who is near: damage unchanged, what follows is not.
4. **View and state.** 1500 ticks of play, man and wolf, with lid, husk, mourner and warden, picture on and off: same hash, with and without
   `--sin=d`. `board_of` answers empty for a missing id (read). No use of freed nodes found (read).
5. **Enemies.** `rules.json` has no line removed; added are only `awe` and `vigil`. `foe_mind.gd` only gains `awe`. Life, damage and blows unchanged (read).

## Damage, 62075b7 to f993bb7

| Art | Old | New | Art | Old | New |
| --- | --- | --- | --- | --- | --- |
| abyssal_fall | 88 | 112 | guard_piercer | 38 | 62 |
| abyssal_fury | 40 | 58 | headsmans_reap | 42 | 62 |
| abyssal_rise | 44 | 62 | headsmans_return | 36 | 52 |
| beast_strike | 74 | 92 | headsmans_sentence | 64 | 84 |
| bonebreaker | 40 | 75 | human_vestige | 20 | 28 |
| dance_of_blades, left, right | 20 | 30 | hunt_rake | 34 | 48 |
| dance_back | 16 | 26 | iron_verdict | 88 | 118 |
| dance_thrust | 24 | 36 | metamorphosis_man | 58 | 74 |
| dance_end | 46 | 66 | offensive_metamorphosis | 42 | 58 |
| earthbreaker | 96 and 30 | 120 and 44 | predators_rend | 32 | 42 |
| | | | rend_bite | 46 | 58 |

Ultimates, last blow only, no damage changed: hunters_requiem push 7 to 9, lift 4.5, fells up to mass 2; soul_devourer push 0 to 4, lift 2.5,
fells up to mass 2; last_sin push 4 to 5, lift 5.

## Run in this session
`run_tests.tscn -- --only=`: reeve 46, vigil 66, ultimate 99, impact 77, wild 37, wall 48, minds 56, arts and combo 180; 0 failed.
`leap_audit --each=150` (both versions), `worth.tscn` at 0.5, 1.0 and 1.5 m. Probes in `/tmp/qa2/p` (not in the repository), 62075b7 in
`/tmp/qa2/base`.

## Not run
Full suite, `check_poc`, `yard_audit`, `body_audit`, `anatomy_audit`, `vault_audit`, `hurdle_audit`, `flow_audit`; frame times; anything rendered, so no
word here on how it looks; Windows; sound. The anatomy numbers of KI-011 and KI-018 were not checked. Dawn in the middle of a jump was not
reached: the change I forced kept him a wolf. Pose keys and shaders were only skimmed.
