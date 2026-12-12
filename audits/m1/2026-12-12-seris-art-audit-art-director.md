# Seris Vaun art audit (art-director), 2026-12-12

Tier: T2 (independent). Author: art-director subagent (file saved by main session; agent scope excludes `audits/`).
Scope: `/mnt/project-files/art-lab/` concept sheet, portrait, contact sheet, demo frames 0160/0610/0905.
Bar (style reference only): Epic Seven sprites, Final Fantasy illustration, Final Fantasy Tactics spatial read.
Limit: judged from memory of the references, no side-by-side captures; animation judged from poses (cloud demo ran at 4-6 FPS).

**Verdict: FAIL. Average 2.6 / 10. Programmer art, not a character deliverable.**

| Criterion | Score | Gap |
| --- | --- | --- |
| Anatomy | 2 | Mitten hands, no knees, no hip/ribcage structure; torso detaches from pelvis in dodge/heavy. |
| Proportions | 3 | Hair-helmet head, stilt legs; heavy sweep twists past any spine. |
| Detail density | 2 | Flat panels, one sigil; no trim, stitching, buckles, wear, layering. |
| Shading/lighting | 2 | One flat tone + one hard shadow; no form, AO, bounce, rim; baked light fights scene light. |
| Face | 2 | Mismatched eyes, no nose structure, stripe scars, polygon jaw, no expression. |
| Hair | 2 | Triangle bangs; back view is a grey cylinder. |
| Costume design | 3 | Coherent ideas, but flat tabard strip, invisible pauldron, nothing says "drowned chapel". |
| Silhouette | 3 | Red column front, tombstone back; only the weapon breaks the outline. |
| Materials | 2 | Steel, leather, wool, hair rendered identically. |
| Colour identity | 5 | Sound plan (oxblood/gold/steel, teal for abilities only); lost under scene light. |
| Weapon design | 3 | Grey sliver; reaper form is a stick; hinge never shown. |
| Animation | 2 | Rigid planes on pins, fin-like cape, no smears/overlap/weight; mesh smears in 0905. |
| Finish | 2 | Uneven line weight, jagged tangents, misaligned joints. |
| Readability at camera distance | 3 | ~110 px, mostly back view: white pill on dark cape; dummies read better. |
| Scene integration | 3 | Scale OK; no rim from torches, card shear in 0905, contact only via shadow. |

## Keep
Name and title (Lantern Warden), drowned-chapel bell-warden hook, lantern holding a stolen soul, Vigil blade<->reaper,
palette roles (warm oxblood/gold vs cold steel, teal only for abilities), amber eyes + ash hair, the rig/runtime pipeline.

## Drop
Every code-drawn shape, the back-view hair, the flat tabard, the ritual circle (reads as a generic pentagram at play distance).

## Redesign brief (prompt guidance; no artist or IP names)
1. Silhouette: asymmetric, top-heavy on blade side; one large layered bell-shaped pauldron; high collar; coat split into two tattered tails; lantern on a chain at left hip. Must read in pure black at 100 px.
2. Back view as identity: large gold-embroidered sigil (closed eye over flame); hair in 2-3 heavy locks with a bell clasp.
3. Values: oxblood wool ~45%, blackened steel 25%, bone-white linen 15%, aged gold 10%, teal soul light 5%. Face and hands highest local contrast.
4. Materials: felted wool with salt-stained hems; blackened plate with worn-bright edges and verdigris; cracked oiled leather; tarnished gold filigree; glass lantern lighting the jaw teal from below.
5. Costume language: drowned-chapel ecclesiastical armour; frayed tabard with embroidered bell rows; small bells on prayer cords; rosary of rusted clappers. Water damage, not gore.
6. Vigil: long single-edged, slightly curved blade, dark spine, polished edge, half-bell bronze guard, visible hinge knuckle. Reaper: blade locks at 90 degrees on a telescoping cord-wrapped haft, lantern hook at the butt.
7. Face: adult woman, late twenties, semi-realistic anime; defined nose bridge, narrow tired amber eyes, faint cheekbone scars, pale skin with cool shadows; composed grief.
8. Hair: long ash-silver, heavy, slightly damp; strand clusters, cool sheen, warm lantern bounce; asymmetric bangs.
9. Rendering: painted anime illustration, soft form shading, rim light, AO, variable line weight. Separate sprite pass: flat layers split by rig part, front 3/4 and back 3/4.
10. Motion: coat tails and bells for overlap; reaper sweep with full-body twist, weight shift, smear frame; transform flash from the hinge.

## For red-team
Originality risk: silver-haired scythe woman is a crowded archetype. Rig cost of bells/chains/tails. Re-run demo at real FPS on Keanu's PC. Model licences.
