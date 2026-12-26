# 0012. Small pixel sprites, rendered from one 3D model

- Status: accepted for the look (Keanu, 2026-12-25, decision card "Pixel art pequena" after the side-by-side video).
- Supersedes: in ADR 0011, the sprite size (~100-130 px) and the source of the frames (ChatGPT sheets).
  Everything else in 0011 stands: pixel art in combat only, HD anime illustration elsewhere, four facings, unshaded card.
- Context: Keanu asked to compare pixel art with a simple low-poly 3D look, sent one reference image for the pixel
  style and asked for smear frames. Both versions of Seris ran side by side in the Art Lab arena. He chose pixel art.
- Decision:
  - The body is a 64x64 frame (Keanu, 2026-12-25). The weapon and its smear are a second, larger layer (144x96) drawn
    over it, because a scythe arc does not fit in 64x64 without shrinking the character.
  - Combat characters are about 54 px tall plus a one-pixel dark outline, few flat colours (Seris: 25), a dark slim body, small bright accents, and
    swings drawn as one solid smear in two or three tones. Shown at a whole-number scale.
  - Frames are rendered by a script from a 3D model of the character (`tools/art_pipeline/lowpoly_model.py`,
    `pixel_render.py`). A clip is keyed once and gives all four facings, on an exact pixel grid with a locked palette.
  - The render is not the final word: detail smaller than a pixel is dropped from the model, the face is a hand-placed
    pixel stamp, and smears are drawn as a crescent on screen. Keanu found the first raw render "estranha".
  - Drawings retouched by hand live in `tools/art_pipeline/overrides/` and replace the rendered ones on every run.
  - The 3D model is a source, never shown in game. The low-poly test moved to `prototypes/lowpoly_seris/`.
- Consequences:
  - The cleanup step of ADR 0011 (grid snap, palette, defringe) is not needed for rendered frames.
  - Measured on Seris: 68 drawings per facing, 272 in total, for 8 clips; the full set renders in under a minute in the cloud container.
  - The face is 5 px wide: expressions and identity must come from portraits and silhouette.
  - Each new character needs a 3D model first. Only Seris proves the route so far.
  - The larger ChatGPT set (`seris_set`, PR 13) stays in the repo as a reference until Keanu asks to remove it.
- Open: the prompt behind the ChatGPT geometry was not saved (ADR 0005 gate 3, see `provenance.json` in the set).
  Not yet run on Keanu's PC. The Combat Lab still sends pose numbers instead of ticks
  (`unit.gd`), so its attacks would hold the first drawing: fixed on 2026-12-25 (`SpriteQuad.show_action` lands the hit drawing on the hit tick).
- Audit: T2, one independent review, `audits/m1/2026-12-25-small-pixel-seris-qa.md` (pass with fixes). It covers the set before
  the 64x64 layers and the redrawn face; those were checked by the author only.
