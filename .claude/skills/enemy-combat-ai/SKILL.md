---
name: enemy-combat-ai
description: >
  Designs and checks what the Vale's enemies do between and during blows: who strikes next, how the others circle, threaten and
  react, new enemy kinds, shields and missiles. Use when a group feels unfair, passive or heaped, when blows land together, when
  adding or tuning an enemy, or when a fight must be harder. Not for his own blows (`attack-timing-and-reach`), how a hit feels
  (`game-feel`) or bodies in walls (`walls-and-camera`).
---

# Enemies that fight as a group

`ValeSim._think` runs one enemy; `FoeMind` (`src/vale/foe_mind.gd`) decides between blows; numbers are in `data/vale/rules.json`
(`foes`, `minds`). ADR 0020 says why.

## Rules

1. **Harder never means more life or damage.** Change who strikes when, from where, and what answers it. Keanu likes the first enemies: their
   life, damage, blows and looks stay unless he asks.
2. **Two blows never land together.** Space the landings (`apart`), not only the beginnings (`breath`): windups differ in length.
3. **Who waits must be doing something**: hold a ring, spread, threaten, take an opening. Standing still for more than a moment reads as broken.
4. **Nobody waits for ever.** The longest waiter goes next; whoever cannot reach him must not hold the others up.
5. **Every wait needs a way out**: a thrower with its back to a wall, a hound he always faces.
6. **Fear begins late** (`startled`). If they step back on the tick they see it, they slip out from under his sweep.
7. **Every kind has its own answer** and shows it: the lid is turned, broken or gone round; the nail is sent back. Test that no single button removes it.
8. A blow that strikes by itself (`then`, `throw`) must ask the same questions as one that was chosen.

## A new kind

`foes` and `minds.kinds` in rules.json; mesh and `TONES` in `vale_foes.gd`; `HordeView.PIECES`; heights in `vale_hud.gd` and `vale_view.gd`;
`ValeSound.voice`. A table without it only fails when one dies on screen, so `minds_test` checks two of them. Place it in `map.places` by replacing, not adding.

## Proof

- `--only=minds` for the rules. New state goes in `FoeMind.state_string`, and `forget()` clears it.
- `tests/minds_audit.gd -- --seeds=10 --who=husk:3,cur:2` plays the same fights with and without the minds. Look at blows within 12 ticks,
  life lost a minute, from behind, still. Fights last seconds: under ten seeds the numbers swing by half. It is a bot, not a person.
- Whatever is thrown must be seen coming: film one and look frame by frame. `horde_foe.gdshader` thins out what stands before him (`her_depth`), nails too until 2026-12-29.
- `tests/foe_sheet.tscn` for looks; `vale.tscn -- --bot --bold --crowd=lid:2,mourner:1 [--old-minds] [--hour=night]` to watch, and read the log for script errors.
