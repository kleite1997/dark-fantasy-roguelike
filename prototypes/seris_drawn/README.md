# Seris drawn from scratch (key pose, not approved yet)

Keanu asked on 2026-12-25 to redo the character from zero, keeping her approved design. `seris.py` places every shape
on the 64x64 grid by hand, with no 3D render behind it. Run: `python prototypes/seris_drawn/seris.py <out dir>`.
`body.png` is the 64x64 frame; `weapon.png` is the larger scythe layer. Animation starts after he approves the pose;
ADR 0012 (sprites rendered from the 3D model) then needs a superseding ADR.

Keanu on that first pose: "podia ficar melhor". `takes.py` draws three slimmer takes with larger shapes (advancing,
mid-swing, standing) into `takes/`; he picks one before any animation.
