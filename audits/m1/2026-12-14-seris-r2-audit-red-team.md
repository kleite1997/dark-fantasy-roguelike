# Seris Vaun round 2: independent audit (red-team)

Target: R1, R2, R3a, R3b and R7 in `/mnt/project-files/art-quality/r1/originals/`, checked against master P9 and two in-engine captures (`r2/`). Gate: `docs/art/production/seris-chatgpt-pack.md` sections 2, 6 and 9. Author: main-session prompts and gpt-image-2 output. Reviewer: red-team. Lenses: creative, experience, production (rig pipeline). Method: by eye only. The tool showed each image downscaled and I could not zoom in. I did not run intake, the 140 px strip or a pixel check, so the edge side of the blade is **not verified** on any sheet.

## Scores (An Face Hair Cost Mat Sil Col Fin Weap Orig Fit)
| ID | Scores | Avg | Main session |
| --- | --- | --- | --- |
| R1 turnaround | 4 4 4 5 4 4 4 3 3 4 4 | 3.91 | 4.4 |
| R3a front | 4 4 4 5 4 4 3 3 3 4 4 | 3.82 | 4.3 |
| R3b back | 4 4 4 5 4 4 4 3 4 4 4 | 4.00 | 4.4 |
| R2 expressions | - 4 4 4 4 - 4 3 - 4 4 | 3.88 | 4.4 |
| R7 portrait | 4 5 4 5 4 - 5 4 - 4 5 | 4.44 | 4.6 |

Why I scored lower: there is a red or magenta keying fringe on the hair edges of R1, R2, R3a and R3b (Fin). R3a's hinge does not read, because the blade comes straight out of the bell mouth. The R1 hinge does not read at sheet scale (Weap 3: I cannot verify it, I have not seen an error). R3a's lower coat goes to a mauve speckle, and in engine the coat reads pink, not oxblood. R2: neutral, determined and faint smile are almost the same face, and hair covers one eye, so every expression rides on a single eye. R7: a diamond micro-pattern runs over the hair and the pauldron (a texture-overlay artefact).

## Cross-sheet consistency
Everything passes on the sides: on all 6 images the pauldron is on her right, the lantern is on her left hip and Vigil is in her right hand. The faded X scar sits on her right cheek on every sheet. The sigil is a closed eye over a flame with no rays everywhere. I found no crosses or other real-world symbols on the character. Originality is fine. Round-1 findings 1 to 5 are resolved, except that the camera is still not clearly 30 degrees high.

## Findings
| # | Sev | File / passage | Problem | Fix |
| --- | --- | --- | --- | --- |
| 1 | **critical** | pack s4 R3 "Left facings are mirrored in engine; asymmetric details ... handled by the rig"; `rig_puppet.gd:44` `scale.x = -1.0` | A mirrored sprite puts the sword in her left hand, the pauldron on her left and the scar on her left cheek. That breaks gate constants which round 1 treated as hard fails. No art exists for a far-side pauldron or a swapped sword arm. | Decide before rigging: either 4 facings (draw the down-left and up-left sprites) or a rig with swappable near/far arm, pauldron and scar parts. Record it as an ADR. |
| 2 | high | R3a: hair mass behind the pauldron, arm and coat; R3b: hair over her left arm and the lantern hand | You cannot cut the loose hair into parts without repainting the arm, shoulder and coat underneath it. | Paint front hair, back hair and loose locks as separate parts, and paint the torso and arms complete underneath. |
| 3 | high | R3a: Vigil crosses the right coat tail and the left shin; R3b: blade runs along the coat edge | The weapon overlaps the coat and leg, so the cut leaves holes. | Draw Vigil as a separate asset, and redraw the sprite with the sword held clear of the body. |
| 4 | high | R1/R2/R3a/R3b hair edges | The red fringe left by alpha keying will show as a pink outline on dark tiles. Cutting the image into parts multiplies the edges. | Defringe or choke the matte at intake. Add a fringe check to `intake.py`. |
| 5 | high | All sprites: coat, sleeves, tabard | The elbows sit inside wide bell cuffs, the thighs are fully hidden and the coat tails carry hanging bells. There is no joint art. | R4 parts sheet, or segmentation plus the budgeted paint-over, before the rig starts. |
| 6 | medium | R3b ribbon vs R1 3/4 back | The ribbon sits on the opposite side of her head. The bulk of the hair also moves from her right shoulder (R3a) to her left (R3b). | Choose one side and lock it in the prompt and the parts sheet. |
| 7 | medium | R3a vs R3b Vigil; figure height | R3a's blade is narrow and curved. R3b's is wider and straighter, with a hooked tip. The R3b figure is about 7% taller on the same canvas. | Use one shared weapon part and normalise the scale at intake. |
| 8 | medium | pack s9 R1 "Neutral A-pose, arms slightly away" | The arms hang inside the coat. This is not an A-pose. | Generate an A-pose sprite at the game angle with the arms clear and the sword separate. |
| 9 | medium | `r2/seris_R3a_in_engine_zoom.png` | At game size the face is a blank white shape, the hair blows out and the oxblood turns pink. | Tune lighting and tonemapping on the sprite material, and rerun the 140 px check. |
| 10 | medium (out of scope) | `rune_circle.gdshader:22` "{7/3} star" in a circle | A {7/3} heptagram inside a circle is close to an existing esoteric seal (Thelema's Star of Babalon). | Use a non-star bell motif, or a {7/2} star without the enclosing circle, and recheck it. |

## Extra assets needed before rigging
1. An A-pose sprite at the game angle, front-3/4 and back-3/4, with the arms clear of the body and the hair behind the shoulders.
2. An R4 parts sheet (or segmentation plus paint-over) with hidden areas complete: torso, thighs, upper arms, back hair, both coat tails with bells, pauldron, lantern with its chain.
3. A Vigil sheet: blade, hinge knuckle and bell guard in side view, with the edge side marked.
4. Face parts (eyes, brows, mouths) at the sprite angle. R2 is drawn at a different angle.
5. Whatever art the decision in finding 1 requires.

## Verdict
Design consistency: **pass**. Use R1, R3a, R3b, R2 and R7 as canon references. Rigging: **fail**. Finding 1 is still open, and no image here can be cut without repainting the hidden areas.
