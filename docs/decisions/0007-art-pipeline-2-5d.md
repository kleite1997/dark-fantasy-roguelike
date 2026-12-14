# 0007 — Art and rendering pipeline for 2.5D

- Status: accepted as direction (Keanu, 2026-12-12); technique chosen after the M0 spikes.
- Partly superseded by ADR 0011 (2026-12-14): in-combat characters are now pixel art.
- Supersedes ADR 0003 for in-game characters (0003's anime direction and hand-drawn cut-ins remain).

## Direction
- Playable characters: HD anime 2D sprites (Epic Seven quality bar), never pixel art.
- Environments: isometric 3D (orthographic camera, terrain with elevation), lit and shadowed.
- Illustration: semi-realistic anime for portraits, key art, summons and skill cut-ins.
- All designs original; references give principles only.

## Candidate techniques (to test in M0)
| Option | How | Pros | Cons |
| --- | --- | --- | --- |
| A. Live skeletal in 3D | Spine or Godot 2D skeleton rendered into a SubViewport, shown on a 3D quad | Runtime blending, small memory | One viewport per character; Spine has no official 3D support ([Esoteric forum](https://fr.esotericsoftware.com/forum/d/29134-spine-godot-extension-adding-spinesprites-to-a-3d-scene-in-godot)); normal maps harder |
| B. Baked frames on a lit quad | Animate in Spine/Godot/any tool, bake to frame sheets (+ normal maps); MeshInstance3D quad with StandardMaterial3D, alpha depth pre-pass for shadows ([example](https://eliornadir.github.io/gamedev/GodotSprite3DNormal)) | Proper lighting and shadows, cheap at runtime, tool-agnostic (AI tools can feed it) | Memory per frame; no runtime blending |
| C. Hybrid | B for gameplay; A or video for cut-ins/summons | Best of both where it matters | Two pipelines |

Directions: isometric play needs 3/4 views. Baseline: author front-3/4 and back-3/4, mirror for 4 facings.
Side-view-only sprites (as in Epic Seven) do not read well in isometric views: this roughly doubles
per-character animation work and is the main art cost risk.

## M0 exit test for the engine
Godot stays if: 8 animated characters + lit iso arena hold 60 FPS on Keanu's PC; sprites receive light and
cast shadows convincingly; no sorting/clipping artefacts at the 4 camera angles. Otherwise re-open the
engine decision (Unity is the fallback candidate).
