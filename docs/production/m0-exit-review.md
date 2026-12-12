# M0 exit review (2.5D tech proof of concept)

_Prepared 2026-12-12 by the main session. Tier T3: independent red-team review in `audits/m0/`, then Keanu decides._

**Question M0 answers:** can Godot carry HD anime sprites in a lit isometric 3D battlefield, with both action
and tactical control?

**Proposed answer:** yes for the engine, at placeholder quality: Godot 4.7.2 stays and the Unity fallback is
dropped. Art quality is not proven: every character so far is procedural placeholder art.

**Gate status: pass with waivers.** Not every criterion is fully met, so passing needs Keanu to accept the
waivers below (red-team T3 report: `audits/m0/2026-12-12-m0-exit-review.md`, verdict "pass with fixes").

## Exit criteria (milestones.md, all required)

| Criterion | Status | Evidence |
| --- | --- | --- |
| Engine test: 60 FPS on Keanu's PC with 8 characters | met | PLAYTESTS.md: 165 FPS V-Sync capped for B, A and rig. Uncapped (RTX 3060 Ti): B ~1950, A ~1730, Skeleton2D rig ~1275 FPS. p95 frame time not measured, only averages. |
| Engine test: sprites receive light and cast shadows convincingly | waiver: Keanu's verdict needed | Light-facing shadow twin + contact blob, backlight + self-lit floor (PR 3). Before/after screenshots in PR 3, cloud software renderer only. Shadow twin follows the moon only, not the torch. |
| Engine test: no sorting/clipping artefacts at 4 camera angles | waiver: not exhaustive | `--camera=0..3` captures for B and rig (8 screenshots). Alpha scissor keeps sprites opaque, so no transparency sorting. Not tested: overlapping characters, a character hugging a wall or step (cards are wider than the collision capsule, so clipping is likely). |
| A replay reproduces identical screenshots | met on Linux cloud only | `tools/check_poc.py --render`: 8 screenshots byte-identical, state hash identical over 2 runs, on every PR since PR 2. One scripted replay; no Windows-recorded replay, no Linux vs Windows comparison, no golden screenshots. |
| Keanu plays it | met, not logged | Keanu played on PC and reported that attack was undiscoverable (fixed). No PLAYTESTS entry for the session itself. |
| Tools verified or rejected | waiver: partly met | Verified: Godot 4.7.2 run (cloud + PC), Movie Maker capture (cloud). Partly verified: option B, option A, Godot Skeleton2D. Not verified: GdUnit4 (custom runner used instead), gdtoolkit (lint hook silently skips), godot-mcp, Spine (not needed so far), AI art tools, Windows export. |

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
- Re-estimate M1: **keep 8-12 weeks.** Coding is faster than planned, but M1 is bound by people and art:
  12+ logged playtests (no external tester yet), 3 animated art tests with nobody named to make them and
  AI tools unverified, and the shared combat setup (party AI, enemies, damage, Resonance) does not exist
  yet. The red-team rejected the first proposal of 4-8 weeks as unjustified. Re-estimate after the first
  variant is playtested.
- Commit share touching `game/` (the metric counts `game/` and tests) since the M0 start: 5 of 10 non-merge
  commits (50%), below the 60% target. The other half are small STATE/record commits; fold those into feature PRs from now on.

## Open issues entering M1
KI-005 (hooks not run in a live Windows Claude Code session; Windows export untested),
KI-006 (option A textures have no mipmaps). GdUnit4 and gdtoolkit verification need install approval.

## Fixes before M1 work starts (from the red-team report)
1. Windows export build verified, so testers can get builds.
2. Replays record the build commit; record one replay on Windows and compare its hash with Linux.
3. Unit tests for combat, replay and tactical time-freeze (currently only arena and grid are tested).
4. Wall-hugging clipping test at 4 angles; physics interpolation check on a 165 Hz display.
5. Decide GdUnit4/gdtoolkit (install needs approval) or update `.claude/rules/gdscript.md` to the custom runner.
6. ADR for the four autoloads (TimeService, Rng, Replay, Capture).

## Vision check (VISION.md, PILLARS.md)
- Supports the vision: HD-ready 2D characters in a lit isometric 3D battlefield work in Godot (no pixel art);
  action and tactical control coexist in one scene; elevation and terrain read clearly.
- Not tested yet, and M1's job: whether "think like a tactician, fight like a duelist" is fun (variants V1-V4),
  party switching and orders, Resonance/bonds, roguelike runs, and whether the Epic Seven quality bar
  survives at gameplay camera distance.
- Nothing in M0 contradicts a pillar or an anti-goal.

Fixed already in this PR: the attack placeholder bar was aligned with facing and hid the hero; it now lies across.
