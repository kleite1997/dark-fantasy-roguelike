# Milestones

Five milestones, each answering one question. Pre-production runs **in parallel** with M0 and M1:
documents are written just in time, when the build needs them. Durations are rough (solo + Claude) and are
re-estimated with measured velocity at the end of M0 and again at the end of M1.

| Milestone | Question it answers | Scope | Exit criteria (all required) | First estimate |
| --- | --- | --- | --- | --- |
| **M0 Proof of Concept** | Does the toolchain work end to end? | Grey room; 1 placeholder anime-style character rigged and animated in engine; move, attack, dodge; input replay; screenshot + video capture; debug overlay | Build runs on Keanu's PC; a replay reproduces the same screenshots twice; each tool in `docs/tech/tool-verification.md` marked verified or rejected | 2-3 weeks |
| **M1 Prototype** | Is the combat fun and does the style work in motion? | 1 enemy with telegraphs; death -> restart loop; tiny room generator; 3 art styles tested as **animated, in-engine** assets (one may be AI-assisted); VISION/PILLARS v1 | Keanu plays 15 min and wants more; 3 outside testers logged in PLAYTESTS.md; art style chosen by Keanu from in-engine footage | 6-10 weeks |
| **M2 Vertical Slice** | Can we make one finished-quality slice of the real game? | 1 biome, 1 boss, full run, meta-progression, first summoning system, UI, audio, narrative fragment, final-quality art | 5-10 testers complete a run; summon economy simulated (10/50/90th percentile players); frame time within budget | 4-6 months |
| **M3 Commercial MVP** | Is there a game people would pay for? | ~3 biomes, 4 bosses, 12-15 enemies, 2 endings + true ending, summoning with pity, Steam page / demo | Demo playtest ratings meet the bar set at M2; zero critical issues; store-ready build | set after M2 |
| **M4 Full Game** | The original ambition | Remaining biomes, characters, narrative depth, secrets, polish, accessibility | Release checklist complete | set after M3 |

Deferred beyond M4 unless Keanu decides otherwise: multiplayer, consoles, real-money monetization,
localization beyond English, recorded voice acting.
