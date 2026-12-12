# M0 exit review (2.5D tech proof of concept)

_Prepared 2026-12-12 by the main session. Tier T3: independent red-team review in `audits/m0/`, then Keanu decides._

**Question M0 answers:** can Godot carry HD anime sprites in a lit isometric 3D battlefield, with both action
and tactical control?

**Proposed answer:** yes, at placeholder quality. Godot 4.7.2 stays; Unity fallback not needed.
Art quality is not proven: every character so far is procedural placeholder art.

## Exit criteria (milestones.md, all required)

| Criterion | Status | Evidence |
| --- | --- | --- |
| Engine test: 60 FPS on Keanu's PC with 8 characters | met | PLAYTESTS.md: 165 FPS V-Sync capped for B, A and rig. Uncapped (RTX 3060 Ti): B ~1950, A ~1730, Skeleton2D rig ~1275 FPS. p95 frame time not measured, only averages. |
| Engine test: sprites receive light and cast shadows convincingly | met at placeholder quality | Light-facing shadow twin + contact blob, backlight + self-lit floor (PR 3). Before/after screenshots in the PR. "Convincingly" is Keanu's call. |
| Engine test: no sorting/clipping artefacts at 4 camera angles | no artefacts seen; not exhaustive | `--camera=0..3` captures for B and rig (8 screenshots). Alpha scissor keeps sprites opaque, so no transparency sorting. Not tested: overlapping characters at close range, tall props in front of sprites. |
| A replay reproduces identical screenshots | met | `tools/check_poc.py --render`: 8 screenshots byte-identical, state hash identical over 2 runs, on every PR since PR 2. Cloud only; not run on Windows. |
| Keanu plays it | met | Keanu played on PC (controls feedback fixed in PR 2: attack was undiscoverable). |
| Tools verified or rejected | partly met | Verified: Godot 4.7.2 (cloud + PC), Movie Maker capture, option B, option A, Godot Skeleton2D. Not verified: GdUnit4 (custom runner used instead), gdtoolkit (lint hook silently skips), godot-mcp, Spine (not needed so far), AI art tools, Windows export. |

## Scope delivered
Isometric arena with 3 elevation levels and holes; 4 camera angles; action move/attack/dodge/climb with frame
data; Tactical Mode with grid overlay and A* move orders; three character techniques switchable with
`--sprite=b|a|rig`; deterministic input replay; debug overlay; screenshot, video and check script.

## What M0 did not prove
- Real art: whether HD anime illustration (Epic Seven bar) survives a 1.7 m card at this camera size and
  distance. The rig character also fills only ~2/3 of its card, so it reads smaller than option B.
- Combat feel: one placeholder attack, dummies that do not fight back, no enemies or AI.
- Tactical depth: one move order; no turn structure, no party, no Resonance.
- Windows export build, controller input, UI.

## Decisions carried into M1
- Character technique A/B/C deferred by Keanu until real animated art is tested (all three stay selectable).
- Spine is not required: the Godot-native rig works. Revisit only if authoring rigs in the editor is too slow.

## Velocity and re-estimate
- M0 was estimated at 3-4 weeks. The playable slice and all exit evidence took about one working day
  (PR 2 opened 17:53, PR 5 merged 21:41, 2026-12-12), with Keanu testing on PC the same evening.
- This speed comes from placeholder art and from code-only work that the cloud can verify alone. M1 is
  bound by things that are not: playtesters (3+ per variant), art style tests, and Keanu's time to play.
- Re-estimate M1: **4-8 weeks** (was 8-12). Code for variants V1-V4 is likely days each; the long pole is
  playtests and in-engine art tests. Re-estimate again at the end of M1.
- Commit share touching `game/` or `tools/` since the M0 start: 5 of 10 non-merge commits (50%), below the
  60% target. The other half are small STATE/record commits; fold those into feature PRs from now on.

## Open issues entering M1
KI-005 (hooks not run in a live Windows Claude Code session; Windows export untested),
KI-006 (option A textures have no mipmaps). GdUnit4 and gdtoolkit verification need install approval.
