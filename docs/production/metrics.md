# Metrics

Measured weekly by the main session and appended to the log below. A metric we can't measure yet says so.

| Area | Metric | How it is measured | Target / signal |
| --- | --- | --- | --- |
| Iteration speed | Task start -> playable build on Keanu's PC | Timestamps in STATE.md | Shrinks over time; < 1 day for small features by M1 |
| Iteration speed | Replay -> screenshots/video loop time | Capture script timing | < 5 min |
| Productivity | Features that reached "playable" this week | BACKLOG.md moves | Trend, not quota |
| Productivity | Share of commits touching `game/` or `tests/` | `git log --stat` | >= 60% during M0-M1 (guards against "docs about a game") |
| Tokens / cost | Usage per task and per week | Usage reported by Claude Code at session end (exact command confirmed in M0) | Compare per task tier; flag tasks > 2x the tier median |
| Quality | Test pass rate on `main` | Test runner output | 100% before merge |
| Quality | Bugs found by QA vs escaped to playtests | KNOWN_ISSUES.md origin column | Escapes trend down |
| Quality | p95 frame time on target hardware | Debug overlay / profiler | <= 16.6 ms (60 FPS) |
| Fun | Playtest feel score and "wants to keep playing" | PLAYTESTS.md | Rising across builds |

## Log
| Week | Notes |
| --- | --- |
| _none yet_ | |
