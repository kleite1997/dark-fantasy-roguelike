---
name: enemy-combat-ai
description: >
  Designs and checks what the Vale's enemies do between and during blows: who strikes next, how the others circle, threaten and
  react, new enemy kinds, shields and missiles. Use when a group feels unfair, passive or heaped, when blows land together, when
  adding or tuning an enemy, or when a fight must be harder. Not for his own blows (`attack-timing-and-reach`), how a hit feels
  (`game-feel`) or bodies in walls (`walls-and-camera`).
---

# Enemies that fight as a group

`ValeSim._think` runs one enemy; the rest asks and answers beside it. Numbers are in `data/vale/rules.json` (`foes`, `minds`). ADRs 0020 and 0021 say why.

| File in `src/vale/` | Decides |
| --- | --- |
| `foe_mind.gd` | who may strike and when, threats, fear, nails in the air |
| `foe_circle.gd` | where each one stands and as what: press, flank, guard, roam, far, or getting away after a blow |
| `foe_ways.gd` | what only one kind has: the lid's wear and balance, the candles |
| `foe_rig.gd` | parts drawn with a weight of their own. Reads the rules, never changes them |

## Rules

1. **Harder never means more life or damage.** Change who strikes when, from where, and what answers it. Keanu likes the first enemies: their
   life, damage, blows and looks stay unless he asks.
2. **Two blows never land together.** Space the landings (`apart`), not only the beginnings (`breath`): windups differ in length.
3. **Who waits must be doing something**: hold a ring, spread, threaten, take an opening. Standing still for more than a moment reads as broken.
4. **Nobody waits for ever.** The longest waiter goes next; whoever cannot reach him must not hold the others up.
5. **Every wait needs a way out**: a thrower with its back to a wall, a hound he always faces.
6. **Fear begins late** (`startled`). If they step back on the tick they see it, they slip out from under his sweep.
7. **Not a queue.** Evenly spaced blows from evenly spaced bodies look like people waiting in line. Blows come in rushes of one to three, then a
   lull; distances differ by role; who has struck gets away and another comes in. Only pressers and flankers may walk up to him.
8. **What flies counts when it lands**: windup plus flight, compared with the others' landings.
9. **Every kind has its own answer** and shows it: the lid is turned, broken or gone round; the nail is sent back. Test that no single button removes it.
10. A blow that strikes by itself (`then`, `throw`) must ask the same questions as one that was chosen.

## How he reads it

- **A wound-up blow is told four ways**: body, voice, the shape of the glint (`ValeView.SIGNS`), and the same bell 18 ticks before. Shape and colour, never
  colour alone. First contact not under 340 ms.
- **An opening is seen on the body, not on a bar.** If a guard does not cover, it is not in front of him: knocked aside, hanging, dragged behind.
- **Heavy things start late, stop late and go past** (`FoeRig.Spring`: low stiffness, little damping). Fast only while they strike.
- **A state the player caused must last long enough to use**, and show its end coming: candles are lit one after another.
- Two blows of one enemy must not begin with the same picture: the shove keeps its hook low (`FoeRig.arm_lifts`).

## A new kind

`foes` and `minds.kinds` in rules.json; mesh and `TONES` in `vale_foes.gd`; `HordeView.PIECES`; heights in `vale_hud.gd` and `vale_view.gd`;
sounds `wake_`, `warn_`, `fall_` of its name (`tools/vale/sounds.py`). A table without it only fails when one dies on screen, so `minds_test` checks two of them. Place it in `map.places` by replacing, not adding.

## Proof

- `--only=minds` for the rules. New state goes in `FoeMind.state_string`, and `forget()` clears it.
- `tests/minds_audit.gd -- --seeds=10 --who=husk:3,cur:2` plays the same fights with and without the minds. Look at blows within 12 ticks,
  life lost a minute, from behind, still. Fights last seconds: under ten seeds the numbers swing by half. It is a bot, not a person.
- `--endless --calm --map` with it: nobody dies, he only turns and strolls, and `MAP` lines give each place for a bird's-eye strip. `beat ... uneven`: how regular
  the blows are (0.37 looked like a queue, 0.55 does not). `heaped`: closer than 1.9 m to another.
- `tests/foe_film.tscn -- --who=lid --play=struck:30,knock:50,wind0:110 --out=dir`: one of them close by, every state in turn, nothing in the way.
- Whatever is thrown must be seen coming: film one and look frame by frame. `horde_foe.gdshader` thins out what stands before him (`her_depth`), nails too until 2026-12-29.
- `tests/foe_sheet.tscn` for looks; `vale.tscn -- --bot --bold --crowd=lid:2,mourner:1 [--old-minds] [--hour=night]` to watch, and read the log for script errors.
