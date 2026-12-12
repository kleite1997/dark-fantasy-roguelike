# Playtests

Every playable build that reaches a human gets an entry, newest first. Keanu's own sessions count.

| Date | Build (commit) | Tester | Duration | Feel (1-5) | Wants to keep playing? | Top 3 observations | Replay / recording |
| --- | --- | --- | --- | --- | --- | --- | --- |
| _none yet_ | | | | | | | |

## Template for notes
- Goal of the session (which pillar or question):
- What the tester did first, without instructions:
- Where they died / got stuck / got confused:
- What they said unprompted:
- Actions for the team (link issues in KNOWN_ISSUES.md):

## 2026-12-12 - M0 PoC performance on Keanu's PC
- Build: branch `m0/poc`, `godot --path game -- --perf`. Hardware: Windows x64, RTX 3060 Ti.
- Result: 165 FPS stable (V-Sync capped), ~6 ms per frame, 8 characters, moon + torch with shadows, no errors.
- Verdict: passes the 60 FPS criterion of the ADR 0007 engine exit test.

## 2026-12-12 - Option A vs B performance on Keanu's PC
- Build: `main` at 33aadb6, `--perf` (8 characters, 2 shadowed lights), RTX 3060 Ti.
- V-Sync on: both 165 FPS. V-Sync off: option A ~1730 FPS, option B ~1950 FPS (A ~11% slower).
- Verdict: both far above 60 FPS; the choice between A and B is visual and pipeline-driven, not performance.

## 2026-12-12 - Skeleton2D rig performance on Keanu's PC
- Build: `main` after PR 5, `--perf --sprite=rig` (8 rigged characters), RTX 3060 Ti.
- V-Sync on: 165 FPS. V-Sync off: ~1275 FPS (B ~1950, A ~1730).
- Verdict: far above 60 FPS.
