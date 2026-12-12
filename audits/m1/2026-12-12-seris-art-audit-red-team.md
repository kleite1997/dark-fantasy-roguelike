# Red-team audit: Seris Vaun character art (M1 Art Lab)

- Target: `art-lab/seris_concept_sheet.png`, `seris_contact_sheet.png`, `seris_portrait.png`, `demo_frame_0160/0610/0905.png`; `docs/art/characters/seris-vaun.md`; `docs/art/art-lab-pipeline.md`
- Author: main session (Claude, `tools/art_pipeline/seris_art.py`). Reviewer: red-team (independent, not the author, not coordinated with art-director)
- Lenses: creative, experience (readability), production (process, AI pipeline)
- Verdict: **FAIL** as a character deliverable. Acceptable only as a grey-box pipeline proof.

## 1. Verdict per lens (bar: Epic Seven sprites, FF portraits/costumes, FFT staging)

| Lens | Verdict | Evidence |
| --- | --- | --- |
| Anatomy | Fail | Portrait: no nose (one shadow wedge), jaw is one curve, neck a tube, shoulders float under pauldrons. Sheet: hands are brown mitts; legs are two dark sticks with no knee or foot. |
| Proportions | Fail | "~7 heads" claimed (sheet, CHARACTER) but the tiny head on a coat-cylinder reads as a peg; nothing defines hips or knees. |
| Detail | Fail | One sigil, two gold stripes, a lantern. FF costumes put several readable details in every zone. |
| Shading | Fail | One flat cel wedge. Portrait face shadow falls on the viewer-left cheek while the sheet says "Light from upper left baked in the layers": the lighting contradicts itself. |
| Face | Fail | Eyes do not sit on one 3/4 axis, mouth is a dash, the scars read as blush strokes. At gameplay scale (demo frames) the face does not exist. |
| Hair | Fail | A helmet cap with three triangle bangs. The back view (sheet, "Back 3/4 R") is a single grey slab covering the whole back. In the contact sheet's back rows it tilts as one rigid paddle. |
| Costume | Fail | Design says "one heavy pauldron on the blade arm" (`seris-vaun.md:12`), but the portrait shows two pauldrons. Generic red coat over black armour with no layering logic. |
| Silhouette | Fail | At play scale (`demo_frame_0160`) she reads as a white column on a dark cape against a blue-violet floor. The placeholder red dummies read better than the hero. |
| Materials | Fail | Steel, leather, cloth and hair share one flat-fill treatment with no specular or texture difference. |
| Animation | Fail / unverified | Cut-out rotations only: dodge is a whole-body tilt to horizontal, hurt is a lean, limbs never foreshorten. Demo footage runs at 4-6 FPS (HUD), so no 60 FPS evidence exists. `demo_frame_0905` shows a sheared, flattened pose clipping a card into the pillar. |
| Finish | Fail | Uniform vector line, no line-weight hierarchy, no painted rendering. |

Severity: **critical** only if anyone treats this as the design of record. Otherwise high.

## 2. Process failures

| # | Finding | Sev | Fix |
| --- | --- | --- | --- |
| P1 | The only T2 audit (`2026-12-12-art-lab-qa.md`) was code QA. Its lenses list has no visual quality lens, so nobody independent looked at the art before the hand-off. | Critical | Any image deliverable gets an `art-director` checklist review plus a red-team visual pass, with screenshots at gameplay scale. |
| P2 | Gate loophole: ADR 0005 gates 4-5 cover "AI-assisted" assets, but Claude-drawn SVG was treated as outside them. An LLM drawing vectors *is* AI-generated. | High | Amend 0005 to say "any asset whose pixels/vectors were authored by an AI agent". |
| P3 | Presentation outran content. The sheet has a title, a framed portrait, a palette and lore copy, but only a 9-pt disclaimer. That is confidence dressed as quality (ANTI_GOALS:18). STATE says "Cloud verified (tests, contact sheets, screenshots, video)", which mixes pipeline verification with art acceptance. | High | Placeholders must look like placeholders: a grey mannequin with "PLACEHOLDER" in the frame, and no portrait or lore layout. |
| P4 | Canon was authored on a placeholder (story hook, special, weapon) without `narrative-architect`. | Medium | Mark the character canon as a draft pending a narrative review. |
| P5 | Anchoring risk: the plan is to train a LoRA "on our own approved sheet" and compare "side by side with this draft" (pipeline doc, Recommendation 2). That would seed the real art from this design. | High | The redesign starts from a brief and from silhouettes, not from this sheet. |

Merge status: I could not verify it. This workspace is not a git repo.

**The gate that would have stopped it:** "No character art leaves a draft branch, and none goes in a concept-sheet layout, without a pass on the checklist in section 4A by an agent other than the author."

## 3. Risks of the AI step

| Risk | Sev | Mitigation |
| --- | --- | --- |
| Consistency across 2 views, 8 clips and the portrait. The asymmetric pauldron, sigil, lantern side and weapon hinge will drift. Mirroring swaps the lantern side. | High | Lock a turnaround first, then generate every view by editing it, not by re-prompting. Keep a per-detail checklist. |
| Layer separation: Qwen-Image-Layered gives semantic layers, not rig parts. Occluded areas (upper arm under the pauldron, torso under the hair, legs under the coat, joint overlaps) do not exist and must be inpainted. Inpainting drifts in style. Roughly 52 layers across 2 views. | Critical | Budget a human paint-over. Test each joint at its maximum animated angle for holes. |
| Style drift: the portrait (semi-realistic) and the sprite (cel) come from different models or prompts. | High | Measure palette ΔE and do a side-by-side review. |
| Licence on 8 GB VRAM: the models that fit and look anime (Illustrious/NoobAI, Civitai LoRAs) are FAIR, non-commercial or unclear. Apache weights say nothing about the training data. Cloud generation costs money (ask Keanu), its terms change, and it uploads our IP. | High | Allowlist models by licence, save the dated terms per ADR 0005 gate 1, and ban third-party LoRAs. |
| Originality: a silver-haired woman in a red coat with a sword that transforms into a scythe is a crowded region. The hinge-and-haft blade is close to a well-known souls-like trick weapon and to a popular western-anime scythe heroine. | Medium | Run reverse-image search on every candidate and a red-team resemblance pass. Redesign the weapon mechanism. |
| Steam disclosure: pre-generated AI content must be disclosed, and that includes Claude-drawn vectors if they ship. | Medium | Keep the provenance log from day one. Re-check the wording before the store page goes live. |

## 4. Pass/fail checklists (all must pass)

**A. Redesign proposals (3 or more, distinct)**
1. Black silhouette at 140 px tall (play height): a blind viewer tells all 3 proposals apart and identifies the front versus the back facing.
2. Grayscale test: 3 or more value groups, and the figure separates from the chapel floor screenshot (mean luminance difference of at least 20%, or a rim).
3. Head count measured on the sheet: 7-7.5 heads. Knees, hips, ankles and a 5-finger hand are drawn.
4. Face construction overlay: eyes on one axis, a nose plane, a jaw-cheek break. The light direction is the same in every image.
5. Costume: every element has a stated function. At least 4 materials are distinguishable in grayscale.
6. The back view has its own design (shoulders, hair parting, back-of-coat detail). No slab.
7. Reverse-image search with no close match, plus a red-team resemblance sign-off.
8. Provenance sheet complete (ADR 0005 gate 2).
9. Keanu ranks them side by side with the reference captures at the same size.

**B. Final rigged sprite**
1. No alpha holes or seams at any keyframe of any clip (automated render on magenta, 0 interior gaps).
2. Named swatches within ΔE2000 ≤ 5 between portrait, sheet and sprite.
3. Source resolution at least 2x display height. Mipmapped, with no shimmer in motion video.
4. PC footage at 60 FPS. Every attack has visible anticipation, contact and recovery frames. Hair and cape deform (not rigid). Swap sprites are used for any pose rotated more than 45 degrees.
5. On-model in all 4 facings, at 4 camera angles, at gameplay zoom and close-up, under 2 lighting setups.
6. No card clipping against props at the 4 camera angles.
7. Art-director checklist passes. Keanu approves from in-engine footage side by side with a non-AI reference (ADR 0005 gate 5).
