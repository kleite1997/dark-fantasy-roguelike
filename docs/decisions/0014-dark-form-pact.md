# ADR 0014: Seris's dark form is a Pact paid in life

- Status: accepted as the direction (Keanu, 2026-12-26); numbers and balance are hypotheses until playtested
- Tier: T2

## Context
The dark form's look and moves are approved. It needed a trigger and an effect in combat before more art is drawn for it.
Options put to Keanu: a Pact paid in life, a gauge filled by fighting, a last stand when she would fall.

## Decision
The Pact. The player turns her at any time (`T`), pays life at once and then by the second, and cannot use Resonance while
it holds. Hits give some life back, never more than she had when she turned. She lets go with `T`, or ends it with the
silent rite, her special in this form. If her life runs out she collapses at 1 HP and is open for a moment.
Serves pillar 4 (power demands sacrifice) and pillar 3 (the bond is the price).

## Consequences
- Numbers live in `party.striker.dark_form` in `game/data/combat/m1_lab.json`. They are hand-estimated.
- Rejected for now: the gauge (passive, no hesitation) and the last stand (rewards nearly losing, no choice of moment).
- Drawings exist for the front right only. In the Combat Lab the other facings reuse them, turned over when she looks
  left. That is a stopgap to try the mechanic; ADR 0009 (four drawn facings) stands for the finished set.
- To learn in playtests: do testers hesitate before turning, do they let go in time, does it replace Resonance entirely?
