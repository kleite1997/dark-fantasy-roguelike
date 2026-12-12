# Combat variants (hypotheses to test)

Owner: `game-designer`. Status: **hypotheses**. None is a decision until playtests pick one (or a new one
that emerges from them). Tactical / Action / Resonance is Keanu's starting model; each variant integrates
the three differently.

## Shared test setup
Same arena (isometric, 3 elevation levels, one chokepoint, one hazard), same party of 3 placeholder
characters (striker, guardian, caster), same enemy group (5 grunts + 1 elite with a telegraphed area attack).
Resonance in every variant: when two bonded characters act on the same target within a window, a combined
ability unlocks (elemental pair decides the effect).

## Variants

### V1 — Command Pause (closest to the original model)
Real-time action by default; you control one character, swap at any time. Press to enter **Tactical Mode**:
time freezes (or drops to 10%), the grid appears on the terrain, you queue moves and skills for every
character. Allies otherwise follow standing orders (aggressive / defend X / hold position / support).
- Bet: freedom to switch between thinking and doing at any moment.
- Risk: pause-spam kills flow; action becomes optional.

### V2 — Tactical Turns, Action Execution (Valkyria principle)
Turn-based at the macro level. On your turn, pick a character on the grid; you then control them **in real
time** with a limited action budget (stamina drains while moving and attacking). Enemies react in real
time during your execution. Then the enemy turn.
- Bet: every action is both a plan and a skill test; clear rhythm, very readable.
- Risk: slower pace; less "Hades flow"; enemy turns can drag.

### V3 — Tempo Gauge (FF7 Rebirth principle)
Pure real-time action. Basic attacks, dodges and perfect parries fill a party **Tempo gauge**. Spending
Tempo opens a slowed tactical menu to fire skills or reposition any party member; grid shows only then.
- Bet: action feeds tactics; skilled play earns more tactical options.
- Risk: tactics become a skill menu rather than positioning; grid underused.

### V4 — Plan & Clash (original candidate)
Each encounter alternates short phases: **Plan** (time stopped, grid visible: place characters, set orders,
pre-commit one Resonance) then **Clash** (8-12 s of real time, you control one character, can swap; allies
execute the plan and react). Elevation and facing locked in during Plan matter in Clash.
- Bet: distinctive rhythm; strong link between plan quality and action payoff; natural Resonance setups.
- Risk: phase boundaries may feel artificial; tuning Clash length is critical.

## Evaluation (same for every variant)
| Criterion | Measure |
| --- | --- |
| Depth | Number of meaningfully different winning approaches found by testers; decisions per minute |
| Flow | Time spent paused vs playing; tester rating 1-5 |
| Accessibility | Time until a new tester wins the test fight; confusion points |
| Originality | Red-team + Keanu: does it feel like its own thing, not a reference mix? |
| Production cost | Animations and AI behaviours needed per character; UI complexity |
| Pillar fit | Pillar 1 test in PILLARS.md |

Procedure: build V1-V4 as switchable modes in one prototype scene (M1 Combat Lab), 3+ testers each,
logged in PLAYTESTS.md with replays. `red-team` audits the comparison (T3); Keanu decides.
