# Tool verification

No tool becomes a required dependency until it is verified here on Godot 4.7.2, on both the cloud
session and Keanu's Windows PC. Status: not verified / verified / rejected, with date and evidence.

| Tool | Purpose | Checks | Status |
| --- | --- | --- | --- |
| Godot 4.7.2 (editor + headless) | Engine | Opens `game/`, runs headless import, exports a Windows build | cloud verified 2026-12-12 (official build, SHA512 matched, headless import + tests + replay OK); Windows PC verified 2026-12-12 (reported by Keanu: `--perf` 165 FPS V-Sync capped, ~6 ms/frame, RTX 3060 Ti, 8 characters, 2 shadowed lights, no errors); Windows export not verified |
| GdUnit4 | Tests | Runs a sample test headless on 4.7.2 (listed build targets 4.5) | not verified; M0 uses a dependency-free runner `game/tests/run_tests.gd` instead |
| gdtoolkit (gdlint/gdformat) | Lint hook | Parses typed GDScript 4.x without false errors | not verified |
| godot-mcp (Coding-Solo) | Run/debug from Claude | Launches project, captures errors on Windows | not verified |
| Spine runtime for Godot | Skeletal animation | Works on 4.7.2; licence terms fit the project | not verified |
| Godot native Skeleton2D/Polygon2D | Skeletal animation | Mesh deformation quality for anime parts | partly verified 2026-12-12 (cloud): code-built rig (12 bones, cut-out parts + one weighted mesh) animates idle/run/attack/dodge via AnimationPlayer inside option A (`--sprite=rig`); attack keys read frame data; deterministic (manual advance); contact sheet `game/tests/rig_sheet.gd`. PC 2026-12-12: ~1275 FPS uncapped with 8 rigs. Not tested: real painted art, editor rigging workflow |
| Sprites in 3D: SubViewport (option A) | Live skeletal characters in 3D | Cost of 8 viewports; normal maps | partly verified 2026-12-12 (cloud): live 2D scene per character renders, lights and casts shadows (`-- --sprite=a`); in cloud software rendering `--perf` ran ~20 FPS vs ~25 for B (relative only); PC 2026-12-12 (RTX 3060 Ti, 8 characters): 165 FPS V-Sync capped, ~1730 FPS uncapped vs ~1950 for B; normal maps not tested |
| Sprites in 3D: baked frames on lit quad (option B) | Lit, shadowed characters | Alpha depth pre-pass shadows, normal maps, sorting at 4 camera angles | partly verified 2026-12-12 (cloud): Y-billboard + alpha scissor renders and sorts correctly at 4 angles; thin shadows fixed with a light-facing shadow-only twin + contact blob; dark back-lit sprites fixed with backlight + small self-lit floor; PC 165 FPS V-Sync capped, ~1950 FPS uncapped; normal maps not tested |
| Movie Maker in cloud (Xvfb + Mesa) | Video capture | Produces correct frames headless | verified 2026-12-12: Xvfb + llvmpipe, `--rendering-method gl_compatibility`, video + byte-identical screenshots across runs |
| Data-driven 2D rig (ArtPuppet) | Characters from layered art | Mesh deformation, springs, events, determinism, 4 facings | cloud verified 2026-12-12: Seris rig (25 bones, 26 parts, 4 spring chains, 8 clips) in `tests/run_tests.gd` (10 checks), `tests/art_sheet.gd`, Art Lab demo screenshots + video; PC FPS not measured |
| Headless Chromium (Playwright, cloud preinstalled) | Render SVG layers and sheets to PNG (`tools/art_pipeline/`) | Transparent per-layer renders | cloud verified 2026-12-12; offline tool only, not a game dependency; not installed on PC |
| AI image/animation tools | Asset experiments | ADR 0005 gates; candidates in `research/ai-art-tools.md` | not verified |
| Skill `pixel-art-sprites` (omer-metin, Apache 2.0) | Pixel-art technique: silhouette, palette, outline, frame timing, export | Loads in Claude Code; content reviewed; checks usable on Seris | cloud verified 2026-12-25: text only, no scripts; checklist applied to the PR 14 Seris sprites. Offline aid, not a game dependency; not checked on PC |
| Skill `art-consistency` (omer-metin, Apache 2.0) | Same character and style across images (character bible, QA checklist) | Loads in Claude Code; content reviewed | cloud verified 2026-12-25: text only, no scripts. Written for AI image generation; not checked on PC |
| Aseprite + `diivi/aseprite-mcp` (MIT) | Pixel-by-pixel sprite editing and animation checks from Claude | Aseprite runs; server starts; edits one Seris clip | not verified; needs Aseprite, which was not found on Keanu's PC |
