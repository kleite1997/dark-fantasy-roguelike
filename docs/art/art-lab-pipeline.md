# Art Lab: character pipeline (M1)

_2026-12-12, Art Lab thread. Status: pipeline built and verified in the cloud. The art in it is a **draft**:
vector layers drawn in code by Claude to prove the pipeline end to end. It is **not** the Epic Seven /
Final Fantasy quality bar, and must not be judged as final art._

## What exists now (playable)
`godot --path game res://scenes/art_lab.tscn` (add `-- --demo` for the scripted showcase).
Keys: WASD move, J/LMB light, L/RMB heavy, Space dodge, R Last Rite, F weapon form, H take a hit,
Q/E camera, Z close-up. In the combat scenes, `-- --sprite=art` swaps every character to the art rig.

| Deliverable | Where | State |
| --- | --- | --- |
| Original character: Seris Vaun, the Lantern Warden | `docs/art/characters/seris-vaun.md` | draft design |
| Concept sheet, portrait, in-game turnaround | project files `art-lab/` (built by `tools/art_pipeline/concept_sheet.py`) | draft art |
| Layered source (front, back, weapon, portrait) | `game/assets/characters/seris/source/*.svg` | draft art |
| Transformable weapon (blade <-> reaper) | `rig.json` bones `weapon/shaft/blade`, value `reaper` | done |
| Reusable rig (25 bones, 26 parts, 4 spring chains) | `game/data/characters/seris/rig.json` | done |
| Idle, run, light, heavy, dodge, hurt, special, form shift | `game/data/characters/seris/anims.json` | first pass |
| Dark fantasy isometric set (ruined chapel) | `data/arenas/chapel_ruin.json`, `src/world/art_set.gd` | done (primitives) |
| VFX: weapon trails, transform flash, ritual circle, release wave, afterimages, hit sparks | `src/vfx/art_vfx.gd`, `assets/shaders/` | done |

## The pipeline
1. **Layered art, one canvas per view.** Each rig part is one layer drawn in place (like a PSD). Today: SVG
   groups (`tools/art_pipeline/seris_art.py`). Tomorrow: Krita/Photoshop layers, or AI images split into
   layers. The contract is only "one RGBA image per part, on a shared canvas".
2. **Cut and register** (`tools/art_pipeline/build_parts.py`): renders each layer alone (headless Chromium),
   crops it, writes `parts/*.png` + `parts.json` (origin and size per part).
3. **Rig as data** (`rig.json`): joints in canvas pixels, part z-order per view, skinned meshes with automatic
   distance weights, spring chains. No editor work needed; a new character is a new JSON + layers.
4. **Animation as data** (`anims.json`): keyframes in degrees per bone, events for VFX/hits, `reaper` for the
   weapon form. Clips can be time-scaled to gameplay frame data (`SpriteQuad.set_clip_frames`).
5. **Runtime** (`ArtPuppet`): Skeleton2D + Sprite2D + skinned Polygon2D in a SubViewport on a lit billboard
   (ADR 0007 option A). Secondary motion (cape, hair, tabard, lantern) is a damped spring per bone on the
   fixed tick, so replays stay deterministic.
6. **Evidence**: `tests/art_sheet.gd` (contact sheet of every clip, both views), `tests/art_pose.gd` (single
   poses for turnarounds), Art Lab `--demo` + `--capture-frames` / `--write-movie`.

## Research: what can produce the real art (Dec 2026)
Checked against ADR 0005 gates. Nothing below is installed or bought; all of it needs Keanu's approval.

| Need | Best open / free option | Best commercial option | Notes |
| --- | --- | --- | --- |
| Concept art + character sheets | Qwen-Image-2512 (Apache 2.0, ~24 GB, GGUF quantised fits less) or Neta Lumina (Apache 2.0, anime) in ComfyUI | Nano Banana Pro / GPT image (reference-sheet consistency), Midjourney (look discovery, drifts on turnarounds) | Illustrious/NoobAI anime models use the Fair AI Public Licence (copyleft, NoobAI non-commercial): avoid for shipped assets. FLUX.1/2 [dev] are non-commercial; FLUX.2 [klein] 4B is Apache 2.0 and fits 8 GB. |
| Same character across views | Qwen-Image-Edit / LoRA trained on our own approved sheet | Scenario (custom model trained on our style) | Train only on our own images. |
| Split art into rig layers | **Qwen-Image-Layered** (Apache 2.0, Dec 2025): image -> N RGBA layers, ComfyUI workflow exists | Manual cut in Krita/Photoshop | Directly feeds step 1 of our pipeline. Needs a 24 GB-class GPU or quantisation; 3060 Ti (8 GB) is tight. |
| Rigging from layers | Our JSON rig (done), Proscenio (GPL-3, PSD -> Blender -> native Godot scene) | Spine (paid), Live2D (paid) | Spine is not needed so far (M0 + this lab). |
| Frame-by-frame extras, cut-ins | Wan 2.x image-to-video (open weights) | Seedance 2.0 / Veo 3 / Kling 3.0 (image-to-video, then extract frames) | Best for ultimates/summons (ADR 0003 hybrid), not for gameplay loops. |
| 3D environment props | TRELLIS.2 (MIT), Hunyuan3D 2.1 (community licence, excludes EU/UK/KR: **not usable** for us in Portugal) | Tripo, Meshy (rigging + plugins) | Stylised low-detail props first; Blender for cleanup. |
| VFX | Godot shaders + particles (done here) | — | No tool needed yet. |

Sources: [open-weights licence survey](https://effoma.com/blog/open-weights-image-generation-licenses-2026/),
[Qwen-Image-Layered](https://huggingface.co/Qwen/Qwen-Image-Layered), [ComfyUI workflow](https://docs.comfy.org/tutorials/image/qwen/qwen-image-layered),
[Illustrious vs NoobAI](https://localaimaster.com/blog/best-local-anime-image-model), [2D rig tools for Godot](https://firebound.github.io/proscenio/project/comparison),
[AI 3D 2026](https://www.3daistudio.com/state-of-ai-3d-generation-2026), [character sheet tools](https://www.media.io/comparison/best-ai-game-character-generators.html),
[video models for sprites](https://loopsprite.pages.dev/extract/guide-ai-video-models-compared.html).
Higgsfield: the project's connector is read-only and the account is on the free plan (10 credits).

## Recommendation (needs Keanu)
1. **Keep this runtime pipeline** (data rig + ArtPuppet in option A). It already does mesh deformation,
   springs, 4 facings, events, weapon transforms and deterministic replays with zero paid tools.
2. **Real art is the bottleneck, not tech.** Two routes, not exclusive:
   - **A. Local open models (free, private):** ComfyUI + Qwen-Image / Neta Lumina for sheets, Qwen-Image-Layered
     for layers, on Keanu's PC. Needs install approval; 8 GB VRAM limits model size and speed.
   - **B. A human illustrator** for the hero sheet and layers (paid), with AI only for exploration.
   Recommended first step: route A on one character (Seris), compared side by side with this draft in engine.
3. **Next tech steps:** normal maps for the card (rim light from torches), 2 more authored views only if the
   back view reads poorly in playtests, and Blender + TRELLIS.2 for props once art is approved.

## Known limits of this draft
- Art quality: flat vector cel-shading by Claude; faces and hands are simple; no painted rendering.
- Back views mirror handedness (the blade arm swaps side), like most 2D games; Keanu to judge.
- Cards are 1000x900 px viewports (wide for weapon sweeps): large cards can clip into tall props when
  hugging them. In the cloud, software GL runs the Art Lab at ~5 FPS; real FPS needs a PC check.
