# Small pixel Seris: independent QA (T2)

- Target: uncommitted working tree vs `56ed63b`, branch `claude/project-thread-t2j6rh` (HEAD `341be82`): ADR 0012, `seris_small/`, `sprite_quad.gd`, `art_lab.gd`, `run_tests.gd`, `tools/art_pipeline/`, `prototypes/lowpoly_seris/`.
- Author: main session (Claude). Reviewer: `qa-engineer`. Date: 2026-12-25. Nothing was fixed by the reviewer.

## What was run
| Check | Result |
| --- | --- |
| `godot --headless --path game res://tests/run_tests.tscn` | 57 passed, 0 failed, exit 0 |
| `... res://tests/audit_m1_combat.tscn` | 19 passed, 0 failed |
| Combat Lab replays A and C, twice each, 2400 frames | hashes match per variant, no script errors (B, D, E not run) |
| `pixel_render.py --out /tmp/qa_px`, byte compare | 272 PNGs and `sheet.json` identical; 46 s on a busy machine |
| Sheet | 272 files, all used, 4 facings x 8 clips, 68 drawings per facing, 25 colours, alpha only 0/255, idle 53-54 px tall |
| Art Lab `--demo --pixel=seris_small`, headless, 1100 frames | 0 script errors, 0 engine errors |
| `provenance.json` | valid JSON; geometry SHA-256 matches the source file |

Hit timing, probed with the real `SpriteQuad` stepped tick by tick (front_right; all facings share the same frame timing):
`slash_light` fires at tick 7 (drawing 3), `slash_heavy` at 26 (drawing 5), `special_release` at 42 (drawing 7). Each is a smear
drawing, and the sheet has smear pixels at those ticks in all four facings. The special has no slack: its smear starts on tick 42.
With `set_clip_frames(…, 30)` all three hits still land on a smear, and every one-shot holds its last drawing.

## Findings
| # | Severity | Finding | Status |
| --- | --- | --- | --- |
| 1 | medium | **Feet are cut off at the bottom of the canvas.** `view()` leaves 3 px under the ground line. Rendering a copy with 14 more rows shows 72 of 272 frames lose pixels, up to 24 px and 5 rows (`back_right_dodge_0`, `front_left_dodge_0..3`, `special_5..8`). Fix: more bottom margin, and lower the card by the same amount in `_setup_pixel` so the ground line stays put. | open |
| 2 | medium | **Combat Lab passes a pose number, not a tick.** `unit.gd:396-405` sends index 0-2 for attacks and 0-3 for run; `_show_pixel` reads ticks. By code reading, attacks, dodge, hurt and run would stay on drawing 0 and no smear would show. No game code calls `set_clip_frames` either. Not a fault today (ADR 0012 says it is not wired), but it blocks the "Next" step in STATE.md. | open, before wiring |
| 3 | medium | **Every tick loads its own texture.** `_setup_pixel` loads each sheet entry, and one-shots repeat a file per tick: 1100 loads and textures instead of 272 (about 61 MB instead of 15 MB as RGBA8), 255 ms at setup, per character. Fix: cache by file name. | open |
| 4 | low | A wrong `--pixel` path now raises a script error every tick: `pixel_scale_for` reads `pixel_height` from an empty dictionary (`sprite_quad.gd:410`). Repro: `art_lab.tscn -- --pixel=/nope`. | open |
| 5 | low | Sets without attack clips (`seris_set`) fall back to idle correctly, but the 3D slash effects are now off for every pixel set, so their attacks show neither swing nor effect. Fix: skip effects only when the set has that clip. | open |
| 6 | low | The light-attack smear is a thin line on the hit tick in `front_left` (132 smear and glow px, against 451 in `front_right`). The swing reads much weaker facing left. | open, art call |
| 7 | low | Tests check clip lengths and files, not that a smear shows at the hit event, nor `clip_frames` fitting, nor fallback. The test comment "both versions" is stale since the low-poly version left. | open |
| 8 | low | Loading uses `Image.load_from_file` on `res://`; Godot warns it will not work in an exported build. Older than this change, but it now matters for the chosen look. | open |
| 9 | low | Leftovers in `prototypes/lowpoly_seris/`: `lowpoly_model.gd` and the `.import` files still point to the old `game/` paths. README says it no longer runs there and names `341be82`, where `--compare` does exist. No dangling reference in `game/`. | acceptable |
| 10 | info | ADR 0005 gate 3 is open: the ChatGPT prompt was not saved. ADR, STATE and provenance all say so. The frames cannot count as final until Keanu confirms. | open, Keanu |

Visual check by eye (40 frames upscaled, five drawings of each of two groups per facing): the sword stays in her right hand and
the lantern on her left in the frames viewed. No frame touches the top, left or right edge. The sword is hidden behind the body in
`back_left` idle and run. Specks of 1-3 loose pixels appear in 64 frames (one or two each), e.g. at the smear tip in
`front_left_heavy_attack_5`; some are the hem bells. Cosmetic (low).

## Claims
ADR 0012: size, colours, drawing counts, facings and the move are true. "About 30 s" was not reproduced (46 s, with a movie
capture running). STATE.md: clips, paths and play command are true; a movie file and log without script errors exist in `/tmp/mov2`,
but the video itself was not reviewed. Keanu's approval was taken from the ADR, not verified.

## Not run
`check_poc.py`, replays B/D/E, any export, real GPU or FPS measurement, Keanu's PC, an in-engine screenshot review.

## Verdict
**Pass with fixes.** No critical or high findings. Fix 1, 3 and 4 before merge; 2 before the set enters the Combat Lab.

## Author follow-up (2026-12-25, not re-audited)
Fixed: 1 (every drawing is lifted so the lowest foot stays inside the frame), 3 (one texture per file), 4 (missing set no
longer errors), 5 (3D effects play for sets without attack clips), 6 (smears redrawn), 7 (smear at every hit is tested), loose specks.
Open: 2 (Combat Lab wiring), 8 (`Image.load_from_file` in exports), 10 (prompt of the source geometry).
Changed after the audit: 64x64 body layer, weapon layer, outline, face stamp.
