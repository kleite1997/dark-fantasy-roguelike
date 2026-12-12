# Milestones

Five milestones, each answering one question (revised for the 2.5D vision, ADR 0006). Pre-production runs **in parallel** with M0 and M1:
documents are written just in time, when the build needs them. Durations are rough (solo + Claude) and are
re-estimated with measured velocity at the end of M0 and again at the end of M1.

| Milestone | Question it answers | Scope | Exit criteria (all required) | First estimate |
| --- | --- | --- | --- | --- |
| **M0 Proof of Concept (2.5D tech)** | Can Godot carry HD anime sprites in a lit isometric 3D battlefield, with both action and tactical control? | Iso arena with 3 elevation levels, 4 camera angles; placeholder anime character(s) via ADR 0007 options A and B; action move/attack/dodge; pause into Tactical Mode with grid overlay and a move order; input replay, screenshots, video; perf scene with 8 characters | ADR 0007 engine test passes (60 FPS on Keanu's PC, light + shadows, no sorting artefacts); a replay reproduces identical screenshots; Keanu plays it; tools verified or rejected | 3-4 weeks |
| **M1 Combat Lab + Prototype** | Which tactics-action integration is distinctive and fun, and does the style work in motion? | Variants V1-V4 switchable in one scene (`docs/design/combat-variants.md`); party of 3 with orders and Resonance; skeleton run (3 encounters + reward); 3 art style tests animated in engine (one AI-assisted) | 3+ testers per variant logged; red-team comparison (T3); Keanu picks a variant (or a new one) and a style from in-engine footage | 8-12 weeks |
| **M2 Vertical Slice** | Can we make one finished-quality slice? | 1 biome, 1 boss, full run, meta-progression, first summoning system, UI, audio, narrative fragment, final-quality characters | 5-10 testers complete a run; summon economy simulated (10/50/90th percentile); frame time within budget | 6-9 months |
| **M3 Commercial MVP** | Is there a game people would pay for? | ~3 biomes, 4 bosses, 6-8 playable characters, enemies, 2 endings + true ending, summoning with pity, demo | Demo ratings meet the bar set at M2; zero critical issues; store-ready | set after M2 |
| **M4 Full Game** | The full ambition | Remaining biomes, roster, narrative depth, secrets, polish, accessibility | Release checklist complete | set after M3 |

Deferred beyond M4 unless Keanu decides otherwise: multiplayer, consoles, real-money monetization,
localization beyond English, recorded voice acting.
