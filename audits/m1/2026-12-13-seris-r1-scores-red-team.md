# Seris Vaun round 1: independent scores (red-team)

Target: `/mnt/project-files/art-quality/r1/originals/*.png` (ChatGPT / gpt-image-2), gate in `docs/art/production/seris-chatgpt-pack.md` sections 2, 3, 6. Author: main session prompts, model output. Reviewer: red-team. Lenses: creative, experience, production. Method: I looked at the full-res originals only. I did not run intake, the 140 px strip or the greyscale strip, so the silhouette scores are judged by eye.

## Scores (An Face Hair Cost Mat Sil Col Fin Weap Orig Fit)

| ID | Scores | Avg | Gate | Spec/compliance |
| --- | --- | --- | --- | --- |
| P1 v1 | 4 4 4 4 5 4 5 4 **2** 4 4 | 4.00 | **FAIL** (weapon) | Pauldron on LEFT (non-sword) shoulder; blade pitted/rust-stained; hinge not visible |
| P1 v2 | 4 3 4 4 5 4 5 4 4 4 4 | 4.09 | pass | Pauldron right, lantern left: OK. Eyes read grey, not amber. Blade is a broad cleaver, not "long, slightly curved" |
| P2 | 3 3 4 4 5 3 4 4 **2** 3 5 | 3.64 | **FAIL** | **Latin crosses** on tabard and sword guard (style block violation); Vigil sheathed, so hinge/edge unverifiable |
| P3 | 4 4 4 3 5 3 4 4 3 **2** 3 | 3.55 | **FAIL** | **Crosses** on lantern finial, capelet, tabard; lilies; generic plate knight |
| P4 | 4 4 4 4 4 5 4 4 4 4 3 | 4.00 | pass (bare) | Sides OK. Sigil eye is **open** (pupil), not closed. Reads as pirate duelist, no salt or water damage |
| P5 | 4 4 4 4 5 4 4 3 **1** 4 4 | 3.73 | **FAIL** | Doubled blade (two overlapping blades at the head); **lantern on RIGHT hip** |
| P6 | 4 3 5 5 4 4 5 4 **2** 4 4 | 4.00 | **FAIL** (weapon) | **Lantern on RIGHT hip** (seen from the back, image-right = her right); no identifiable hinge; blade lies across the back of her neck with the convex edge toward her |
| P7 | 4 5 5 5 5 n/a 5 4 n/a 4 5 | 4.67 | pass with fixes | **Pauldron on her LEFT shoulder**; pauldron eye has radiating rays (close to the Eye of Providence); hair-bell finial looks cross-like (check at 100%) |
| P8 | 4 4 4 4 3 5 4 4 4 4 3 | 3.91 | **narrow fail** (avg) | Sides OK. **Background is a dark vignette, not transparent** (fails intake alpha/key check). **Eye-level camera, not 30 degrees high.** About 7.5 heads tall, not 6.5. Pauldron eye is open |

Where I disagree with the provisional scores: P6 4.5 becomes a fail, and P1 v1 3.9 becomes a hard fail rather than a near miss. P8 4.5 comes down to 3.91 because it misses its own type-C spec on three counts. P2 and P3 are not just low scores: they break a non-negotiable (no real-world religious symbols). P7 is the best image, but it contradicts the pauldron rule.

## Findings

| # | Sev | File / passage | Problem | Fix |
| --- | --- | --- | --- | --- |
| 1 | high | P8 vs pack s3 P8 "30-degree high camera ... 6.5 heads ... transparent background" | The sprite Keanu likes is not an isometric sprite. With an eye-level camera, long proportions and no alpha, R3 and R4 would inherit the wrong camera and head ratio, and 140 px face readability suffers. | Do the round 2 R3 from P8 as reference and restate the camera, head ratio and alpha. Reject any output without a real alpha channel at intake. |
| 2 | high | P7 vs s2 constants / pack s3 P1 "pauldron ... on the sword side" | The portrait puts the pauldron on the opposite shoulder from P8. If the portrait becomes canon, the rig and the splash disagree. | Regenerate P7 with P8 attached: pauldron on her right, lantern in her left hand. |
| 3 | high | P7 vs P8 rendering | Painterly semi-real face (P7) against clean cel anime (P8). The faces would not read as the same woman: different nose, jaw and age. | Pick one face. Generate R2 expressions from P8's face, then repaint the portrait over P8's face, not the reverse. |
| 4 | high | P5, P6: lantern on right hip | The hip rule holds in only 4 of 7 full-body images, so the model drifts on handedness. | Name the side in every prompt and also describe it in image terms ("lantern on the viewer's right in front view"). |
| 5 | medium | P4, P7, P8 sigils | Open or rayed eyes are not the specified closed eye, and a rayed eye drifts toward a real religious symbol. | "Closed eye (downturned lashes, no pupil, no rays) above a flame." |
| 6 | medium | P8 materials / fit | Flat crimson, no wool texture, no salt or water damage, a noble's jabot. The drowned chapel is missing. | Add salt-crusted hems, damp darkening on the lower coat and oxblood (not crimson), and swap the jabot for a bone-white linen collar. |
| 7 | low | P1 v2 Vigil | A cleaver that reads well but goes against "long, slightly curved". | Keep its visible hinge mechanism and slim the blade to P8's profile. |

## Recommendation for round 2
Master design: **P8** (silhouette, sides correct, Keanu's preference), regenerated with fixes 1, 5 and 6 before R1 to R4 start. Borrow from **P6** for the back: the closed eye over flame on the coat back, the bell-clasped braid and the bell-fringed tails. Fix its lantern side. Borrow the **P1 v2** hinge construction for Vigil. Use **P7** only as mood and lighting reference until it is regenerated from the P8 face (fixes 2 and 3). Drop P2, P3 and P5. Keep P5's folded-haft idea as a separate weapon sheet later.

Verdict: **pass with fixes** for the P8 + P6 + P1 v2 combination. No proposal is canon-ready as-is.
