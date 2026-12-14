# Seris 3D experiment (ADR 0010 gate), 2026-12-14 — result: not approved, paused

Record of what was tried, what worked technically, and why Keanu rejected the look. The gate step 2
of ADR 0010 (Keanu approves the toon look at game scale) was **not passed**. 3D work is paused until
Keanu picks a direction.

## What was tried
| Step | Tool (licence) | Result |
| --- | --- | --- |
| Image-to-3D from R4a A-pose | Meshy free | Good front, invented back; download needs paid plan. Keanu chose not to pay. |
| Image-to-3D | TRELLIS.2 (MIT) HF Space | Failed: free GPU quota too short (needs 360 s). |
| Image-to-3D | TRELLIS v1 (MIT) official Gradio API, from Keanu's PC | Worked, free. `source/seris_trellis1_v1.glb`: ~16k faces, one 1024 texture, no normals, metallic 1.0. |
| In engine | `scenes/model_lab.tscn` + `toon.gdshader` / `toon_outline.gdshader` | Imports and reads at game scale; face blank and blurry, hands crude, single-shell mesh. |
| Quick rig | Blender 5.3 script, bone heat weights | Worked (0 unweighted verts). Coat and hair stretch with the legs. |
| Rig v2 | Rigify + extra coat/hair bone chains with follow-through | Worked; still one shell, sash folds between legs. |
| Mixamo | Adobe Mixamo (free, royalty-free use in games) | Auto-rig worked; Great Sword pack (52 clips) applied. |
| v3 | R4a front reprojected onto the mesh (2048 bake), coat tails split to a separate mesh, simulated bone chains on coat/hair per clip | Face reads from the front, but the 3D shape is still TRELLIS: side/back fall back to the old texture with visible seams, hair flattens in bent poses. Keanu: "ficou super estranho". |
| Community skills | character-artist (MIT), blender-rigging-animation (MIT) | Text guidance only; no measurable quality gain. Concept to 3D Character not audited (needs account; its generator Hunyuan3D excludes the EU). Cascadeur not installed (free plan non-commercial, .casc export only). |

## What we learned
- The ceiling is the AI-generated mesh, not rig, shader or animation. Single-shell output, a blank
  face and weak hands cannot be fixed by rigging, texture projection or prompting-style skills.
- Reaching the Epic Seven-like bar in 3D needs a hand-built or properly cleaned model (separate
  body/clothes/hair meshes, modelled anime face). That is modelling work, not automation.
- Mixamo + Godot pipeline works for any humanoid model that gets there (useful later).

## Technical leftovers kept
- `game/src/art_lab/model_lab.gd`: loops idle/walk, N/B cycles clips, keeps meshes that already have
  normals, measures skinned meshes in skeleton space (fixes a Mixamo rig being scaled x272).
- Toon shaders in `game/assets/shaders/`.
- Off-repo on Keanu's PC (not committed): `GameDev\seris3d\` (rig scripts, .blend files, Mixamo files,
  v3 GLB and comparisons, the two audited skills).
