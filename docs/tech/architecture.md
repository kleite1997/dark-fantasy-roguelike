# Structure of the game

Read from the joint branch at `8848345` (2026-12-29); all paths below are there. Check a name before relying on it. The tactical game's sketch is
`architecture-2-5d.md`, history now.

## Three layers, one direction
```
rules (…Sim)  ->  picture (…View, rigs, camera, sound)      input and scene: vale_lab.gd
```
- **Rules** run 60 times a second, know nothing of the picture, and take all chance from one seeded source. Same input, same state: replays
  compare `state_string()`.
- **Picture** reads the rules and the events they send. It never changes them. Bodies are posed once per tick, not once per drawn frame.
- **Numbers** are in `game/data/vale/`: `rules.json` (hero, enemies, death, hours), `arts/*.tres` (one file per skill), `combos.json`,
  `impacts.json`, `walks.json`, `iron.json` (measured by `tests/iron_measure.gd`, never by hand).

## Who owns what (`game/src/vale/`)
| Question | Owner |
| --- | --- |
| May a body stand or move there? | `ValeTerrain.travel`: the only door for movement |
| Whom does a blow reach? | `ValeSim.struck` |
| What happens when a blow meets the hero? | `ValeSim._meets`, which asks `defence/guard.gd` |
| What an enemy does between blows | `foe_mind.gd`, with `foe_circle.gd`, `foe_path.gd`, `foe_ways.gd` |
| A skill: what it is, carrying it out, what is learnt | `arts/art.gd`, `art_runner.gd`, `art_kit.gd` (ADR 0015) |
| What may follow what | `arts/combo_ways.gd` (ADR 0017) |
| Poses of skills | `arts/*_poses.gd` |
| Feet, walk, turns, leap | `heroes/gait.gd`, `stride.gd`, `turning.gd`, `vault.gd` |
| Limbs out of the body, out of walls | `heroes/clearance.gd` with `anatomy.gd`; `heroes/body_room.gd` |
| What an impact leaves in the world | `impact/` |
| Camera | `vale_eye.gd` |
| Test yard with every kind of obstacle | `yard/` (`--yard`) |

A new skill is a `.tres`, poses and perhaps a line in `combos.json`. A new enemy is data plus a `category` for each blow. A new way of behaving
is an object the sim asks, like `Guard` or `FoeMind`.

## Debt, to be paid when the joint version is calm
- **Long chains of inheritance**, left from trying heroes one after another. Rules: `ArtsSim > ReeveSim > KnightsSim > PiercedSim > WerewolfSim >
  HoundSim > HeroSim > ValeSim > HordeSim`. The man's body: `HeroReeve > HeroGleaner > KnightRig > HeroPierced > HeroOath > HeroKnight > HeroRig`. A change low in the chain
  reaches every hero. Do not add a link; fold the ones that have one heir left.
- **Rejected heroes** still in `heroes/`: 18 scripts, about 146 KB, that `vale.tscn` never reaches (found by following names from the scene,
  2026-12-29; check again before removing). `hero_gleaner.gd`, `hero_martyr.gd`, `hero_vigil.gd`, `hero_oath.gd` and `hero_knight.gd` look rejected but are in use.
- **Two very large files**: `wolf_reeve.gd` (87 KB) and `hero_reeve.gd` (71 KB).
- **17 of the 22 audit tools print and cannot fail** (they end with `quit()` and no code). Those that guard something in `docs/APPROVED.md`
  come first. `ground_audit` always fails: it needs its known exceptions written down.
- **Checks still to write** for what Keanu approved: the five world stops, Iron Verdict's posture, who is hit beside the line, the reach rule.
- `run_tests` without `--only` leaves out the suite `vigil`.
