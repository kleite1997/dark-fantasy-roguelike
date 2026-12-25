---
name: pixel-look
description: >
  Turns an approved character picture into a real 1x pixel sprite at a planned height, then makes further poses,
  views and characters from that sprite without its build changing. Writes the prompt and reference picture for an
  image model (ChatGPT, by hand) and reads the answer back onto an exact pixel grid. Use for new combat sprites,
  key poses, other facings, or cleaning an AI-drawn sprite. Not for hand editing or animation timing
  (`pixel-art-sprites`) or illustrations (`art-consistency`).
---

# Pixel look

An image model draws well but cannot place pixels. `scripts/pixel_look.py` gives it a ruler to draw beside, then
measures the picture that comes back and reads one colour per grid cell. No command here generates an image or
uses the network.

Needs Python 3.10+, numpy and Pillow (scipy recommended). Every command writes a new `--output-dir` and refuses an
existing one. Below, `PL` is `python .claude/skills/pixel-look/scripts/pixel_look.py`.

## First sprite of a character

1. Start from an approved design: a cut-out PNG with clean alpha and small proportions (about 4 to 5 heads). At 60 rows
   a 7.5-head figure loses its face.
2. `PL ask-redraw --design <cutout.png> --subject "<who, one sentence>" --height 60 --output-dir <ask>`
3. Look at `<ask>/master.png` (the ruler). It costs nothing: fix the design or the height now, not after generating.
4. Keanu gives ChatGPT `<ask>/reference.png` first, `<ask>/design.png` second, and the text of `<ask>/prompt.txt`,
   and sends back the original PNG (not a screenshot).
5. `PL redraw --image <answer.png> --request <ask> --name seris --output-dir <sprite>`
6. Look at `seris-review.png` and `seris-grounds.png`. A take that misses is generated again, not repaired by hand.

## From that sprite

| Need | Commands |
| --- | --- |
| Pose, weapon, expression | `ask-pose --master --change`, then `pose`; only the changed cells are taken |
| Another facing | `ask-view --master --view`, then `view` |
| Another character at the same scale | `ask-cast --master --who --subject`, then `cast` |
| Check that heights match | `lineup --master --item` |

`--help` lists the flags; [pixel-looks.md](references/pixel-looks.md) explains each route and its failures.

## Project rules (these win over the reference file)

- `route_media.py`, `master_still.py`, `key_poses.py`, `pixel_motion.py` and the sibling skills named in the
  reference are not installed. Do not add them, an API key or a paid route without Keanu's approval.
- Body frame 64x64: ask for about 60 rows so the outline fits. Scythe and smear arcs go on their own larger layer.
- Prompts never name a game, studio or artist (ADR 0005). Do not use a sprite from a published game as `--how`,
  `--master` or `--design`; start from Seris's own art.
- The command is not the judge: Keanu approves one key pose before any animation. Keep prompt and source for provenance.
