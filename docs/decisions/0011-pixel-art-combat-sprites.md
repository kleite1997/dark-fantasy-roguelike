# 0011. Pixel-art combat sprites, anime illustration elsewhere

- Status: accepted (Keanu, 2026-12-14, "avançamos" after the pixel-art test)
- Supersedes: the "never pixel art" rule in ADR 0007 and VISION.md, for in-combat characters only.
- Context: every route to an animated HD anime Seris failed Keanu's bar: code-drawn SVG layers,
  a cut-out rig from a generated parts sheet (PR 12), AI 3D (Meshy, TRELLIS, Mixamo; ADR 0010 paused).
  The common cause is animation: a painted HD character needs a rig or many painted frames, which a
  solo + AI team cannot produce at quality. Keanu asked to try pixel art in the style of tactical
  gacha RPGs that pair pixel battle sprites with HD illustrations.
- Test (PR 13, thread "Test Seris as pixel art sprite"): three sources in the Art Lab arena.
  1. Approved art downscaled and quantised: faithful, but the face is unreadable at 7.5 heads and a
     walk cannot be made from one still.
  2. PixelLab (free tier): 64 px maximum, skeleton-template walk looks stiff. Rejected by Keanu.
  3. ChatGPT image generation with the approved R4a sheet as reference: chibi (~5 heads, ~110 px),
     6-frame idle and 8-frame walk drawn frame by frame, consistent frames within the sheet.
     Best result; Keanu approved the direction. Canon drift remains (sigil eye drawn open, lantern
     flame lime instead of teal) and must be fixed in the cleanup pass.
  - Scope of the evidence: ONE facing (front-right), idle and walk only, rendered in cloud software GL.
    Four drawn facings, the pixel back view, combat clips, cross-sheet consistency and pixel stability
    on Keanu's PC are not proven yet: the Seris full set must prove them (see audit conditions).
- Decision:
  - In combat, characters are frame-by-frame pixel-art sprites, about 5 heads tall, ~100-130 px,
    four drawn facings (ADR 0009), shown unshaded on the 3D billboard card at a whole-number pixel
    scale (`SpriteQuad --pixel`).
  - Portraits, dialogue, gacha/summon screens, key art and cut-ins stay HD anime illustration
    (ADR 0003 and 0007 unchanged there).
  - Environments stay isometric 3D for now; whether they should move toward a pixel look is open.
- Consequences:
  - Each character needs 4 facings x (idle, walk, attack, heavy, reaper-form variants, combo/counter,
    hurt, dodge, special, KO) frame sheets: roughly 300-400 frames. Measure the real cost on Seris before
    committing the roster to this route.
  - Lighting trade-off: pixel sprites are drawn unshaded (scene light washed the palette out), which drops
    ADR 0007's "sprites receive light" rule for them. Readability against lit maps relies on the outline,
    a dimming tint and the contact shadow; test an ambient tint before the vertical slice.
  - Look risk: pixel sprites in lit 3D tactics maps resemble a well-known publisher's style. Our own
    signatures go in the art bible; no game titles or that publisher's style label in prompts or store copy.
  - AI sheets are not on an exact pixel grid: a cleanup step (grid snap, shared palette, outline,
    defringe) is required before frames count as final; human approval stays the quality gate.
  - The skeletal rig pipeline (ADR 0008 rig) and the 3D route (ADR 0010) are paused, not deleted.
  - AI asset rules (ADR 0005) still apply: licence, provenance, Keanu approval, Steam disclosure.
- Audit: T3. Red-team review `audits/m1/2026-12-14-pixel-art-pivot-red-team.md`: pass with conditions
  (one-facing evidence, cost, cleanup tool with locked palette/height, provenance, lighting and pixel
  stability, own visual signatures, Seris full-set acceptance criteria). Keanu has the final say.
