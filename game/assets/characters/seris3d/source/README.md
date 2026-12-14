# Seris: image-to-3D source meshes (TRELLIS v1)

Raw output from an image-to-3D model. Not cleaned up, not rigged.

- Tool: Hugging Face Space `trellis-community/TRELLIS` (model `microsoft/TRELLIS-image-large`), licence MIT
- Input: `docs/art/reference/seris_R4a_apose_front_right.png` (background removed by the Space)
- Settings: ss_guidance 7.5 / 12 steps, slat_guidance 3.0 / 12 steps, stochastic, mesh_simplify 0.95, texture_size 1024
- Date: 2026-12-14

| File | Seed | Size | Faces | Verts | Texture |
|---|---|---|---|---|---|
| seris_trellis1_v1.glb | 0 | 1.9 MB | 16,175 | 13,452 | 1 material, 1024x1024 |

The mesh is normalized to a height of 1.0 unit; scale it to about 1.7 m.
`previews/` holds Blender 5.3 Eevee renders (front 3/4, side, back).

Known issues: blurry face partly covered by hair, lumpy hands, a lump at the left shoulder,
a single fused mesh (hair, cape and body not separated), lighting baked into the texture, no weapon.
