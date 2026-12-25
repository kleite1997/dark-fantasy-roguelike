# Low-poly Seris (style test, not used by the game)

The 3D half of the side-by-side test of 2026-12-25. Keanu chose small pixel art (ADR 0012), so the model, its shader
and its blade smear were moved here out of `game/`. Commit 341be82 is the last one where it runs in the Art Lab
(`--compare`). The geometry itself is still in use: `tools/art_pipeline/pixel_render.py` draws the sprites from it.
