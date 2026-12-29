# ADR 0015: Arts are data, carried out by one runner

- Status: proposed (architecture, T2); the arts themselves and all numbers are hypotheses until Keanu plays them
- Asked for by Keanu, 2026-12-27: a modular skill system, three paths, combos, ultimates, in eight phases

## Context
Every blow so far is written into a sim class (`HeroSim` ... `ReeveSim`), its body into a rig and its look into a view. Some
thirty planned arts done that way would mean thirty branches in each of three places, and every one of them a new chance to walk
through a wall.

## Decision
| Part | File in `game/src/vale/arts/` | Knows |
| --- | --- | --- |
| What an art is | `art.gd`, with `art_blow.gd`, `art_step.gd`, `art_link.gd`; one `.tres` each in `game/data/vale/arts/` | Only numbers and names |
| Every art there is | `art_book.gd` | Reads the folder, reports faulty data |
| What he has learnt and wears | `art_kit.gd` | Grades, what an art needs, three buttons for each body, full refund |
| Carrying one out | `art_runner.gd` | Ticks, steps, blows, ways out. No art by name |
| The door to the world | `arts_sim.gd` (`ArtsSim extends ReeveSim`) | Walls, foes, damage, saves |
| How the body moves | `art_poses.gd`, `art_pose.gd`, `arts_wolf.gd` | Drawn extremes; a follow-up starts in the pose the one before was left in |
| What is seen and heard | `arts_view.gd`, `vale_sound.gd` | Marks and impact strength read from the blow |

Rules that hold for all of them:
1. **Nothing moves or strikes but through the existing collision doors.** The runner asks for metres; `_carry_him` gives what there
   is room for. Whoever is behind stone is not hit. An art may only say otherwise with a written reason (`through_stone`).
2. **No clocks.** A used art is blunt until a few of his own blows have landed (`whet`), or after a long while (`tires`).
   This makes him fight between arts. In one chain each art fits once, so no chain feeds itself.
3. **Combos are links in the data**: which button, from which tick to which, after a hit, with broken foes in reach, or by itself.
4. **A grade opens something** (a second swing, a link, holding firm). No grade is a percentage.
5. **The iron passes.** Each foe is struck on the tick the drawn iron gets to him; the angles are read off the body.

## Consequences
- Adding an art: a `.tres`, a list of poses, nothing else, unless it does something no art did before.
- `ReeveSim` and everything before it did not change. Two constants in the rigs became `static var` so arts can add their strokes.
- Old saves open; the `arts` part of a save is optional and never trusted.
- The old tree (Reaper, Toller, Debtor) keeps working until the new one has its screen (phase 5); then its embers go back to the player.
- In a normal game no art can be learnt yet. `--arts=all` gives them all, for trying out. Keys 1, 2, 3.
- Rejected: one script for each art (freedom, but walls and saves would have to be got right each time); `AnimationPlayer`
  tracks (the bodies are solved in code and have no clips).
- Decided by Keanu, 2026-12-28: "perfect defence" is a new parry with the pole for the man. Built with the combos.

## Amendment, 2026-12-28 (quality rework)
- Feet are not keyed in the body's space any more. `ArtPoses.WALKS` says when each foot steps and where to; between steps `ArtPose.stand`
  holds it in the world. The wolf's hands do the same when they carry it. The drawn body only; the rules do not read it.
- The rules for poses and the tool that measures them: `.claude/skills/combat-bodies`, `game/tests/pose_audit.tscn`.
- `beast_halt` is what the charge ends in when stone stops it. It has no blow.
