# 0013. Combat sprites are drawn pose by pose, not rendered from 3D

- Status: accepted for Seris (Keanu, 2026-12-25). Supersedes the source of frames in ADR 0012; small pixel art stays.
- Tier: T2

## Context
Keanu rejected the sprites rendered from the 3D model and two sets of code-drawn sprites, then approved a generated 64x64
drawing. Moving and tilting that one drawing looked like a paper doll.

## Decision
- Every key pose is its own generated drawing, made from the approved one, read back to 1x in a fixed palette.
- The scythe, hair and coat drag, light, dust, debris and impact frames are added in code, per 60 Hz tick, deterministic.
- The body stays 64x64 in scale; action pictures use a 240x150 canvas with a pivot under the feet.
- Effects cast no shadow. Whole-screen impact frames are data in `sheet.json` and can be switched off.

## Consequences
- About 33 drawings per facing for the normal form. Three facings are left, and a dark form needs its own poses.
- Animations are re-timed in code without new drawings.
- The gates of ADR 0005 (disclosure, consistency, approval) still apply before release.
