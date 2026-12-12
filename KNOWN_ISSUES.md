# Known issues

Open problems that are not fixed yet, most severe first. Remove an entry when it is fixed and verified.

| ID | Severity | Area | Problem | Reproduce (replay file or steps) | Found | Owner |
| --- | --- | --- | --- | --- | --- | --- |
| KI-001 | medium | tooling | Project not yet opened on Keanu's Windows PC; 60 FPS engine test (ADR 0007) not run; hooks not run in a live Windows session | Open `game/project.godot` in Godot 4.7.2, run with `-- --perf` | 2026-12-12 | Keanu + main session |
| KI-002 | medium | rendering | Option B billboard sprites cast thin line shadows when the light is side-on | `tools/check_poc.py --render`, frame 426 | 2026-12-12 | developer |
| KI-003 | medium | rendering | Sprites facing away from the key light read almost black; needs rim light or minimum light | same, frames 300 and 426 | 2026-12-12 | art-director |
| KI-004 | low | tooling | FPS in the cloud is software rendering (~27 FPS), not meaningful for performance | `--perf` in cloud | 2026-12-12 | main session |
