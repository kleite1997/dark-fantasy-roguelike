# Tool verification

No tool becomes a required dependency until it is verified here on Godot 4.7.2, on both the cloud
session and Keanu's Windows PC. Status: not verified / verified / rejected, with date and evidence.

| Tool | Purpose | Checks | Status |
| --- | --- | --- | --- |
| Godot 4.7.2 (editor + headless) | Engine | Opens `game/`, runs headless import, exports a Windows build | not verified |
| GdUnit4 | Tests | Runs a sample test headless on 4.7.2 (listed build targets 4.5) | not verified |
| gdtoolkit (gdlint/gdformat) | Lint hook | Parses typed GDScript 4.x without false errors | not verified |
| godot-mcp (Coding-Solo) | Run/debug from Claude | Launches project, captures errors on Windows | not verified |
| Spine runtime for Godot | Skeletal animation | Works on 4.7.2; licence terms fit the project | not verified |
| Godot native Skeleton2D/Polygon2D | Skeletal animation | Mesh deformation quality for anime parts | not verified |
| Sprites in 3D: SubViewport (option A) | Live skeletal characters in 3D | Cost of 8 viewports; normal maps | not verified |
| Sprites in 3D: baked frames on lit quad (option B) | Lit, shadowed characters | Alpha depth pre-pass shadows, normal maps, sorting at 4 camera angles | not verified |
| Movie Maker in cloud (Xvfb + Mesa) | Video capture | Produces correct frames headless | not verified |
| AI image/animation tools | Asset experiments | ADR 0005 gates; candidates in `research/ai-art-tools.md` | not verified |
