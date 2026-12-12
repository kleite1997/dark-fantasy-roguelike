# Known issues

Open problems that are not fixed yet, most severe first. Remove an entry when it is fixed and verified.

| ID | Severity | Area | Problem | Reproduce (replay file or steps) | Found | Owner |
| --- | --- | --- | --- | --- | --- | --- |
| KI-002 | medium | rendering | Option B billboard sprites cast thin line shadows when the light is side-on | `tools/check_poc.py --render`, frame 426 | 2026-12-12 | developer |
| KI-003 | medium | rendering | Sprites facing away from the key light read almost black; needs rim light or minimum light | same, frames 300 and 426 | 2026-12-12 | art-director |
| KI-005 | low | tooling | Hooks not yet run in a live Claude Code session on Windows; Windows export not tested | Run a Claude Code session on the PC | 2026-12-12 | main session |
