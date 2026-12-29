---
name: performance-profiling
description: >
  Measures how fluid the Vale is and finds what causes a stop, a slow fight or a slow tick, with numbers that can be compared. Use when
  the game stutters, before and after adding lights, meshes, effects or enemies, when someone quotes FPS, or when preparing a build to be
  measured on Keanu's PC. Not for how a hit feels (`game-feel`) or whether something can be seen (`walls-and-camera`).
---

# Where the time goes

Keanu's rules: no quality is cut to raise FPS; a stop matters more than an average; nothing is called fast on Windows until it ran there.

## Three different questions

| Question | Measure | Where it counts |
| --- | --- | --- |
| Are the rules slow? | `tests/crowd_audit.gd`: microseconds a tick, middle and worst, 1 to 10 enemies | anywhere; compare on the same machine, nothing else running |
| Is drawing slow, or handed over slowly? | `VAELORN.exe -- --bench=C:/path/f.txt --bench-part=quick` (columns `GPU ms`, `hand over`, `scripts ms`) | only on a real card |
| What stops it? | `--bench-part=stops`, then the `.stops.csv` beside it: each stop and what the game knew of it | only on a real card, cold and warm |

This container draws in software. **Its frame times say nothing about a PC**: use it only for counts (draws, meshes, lights, nodes) and for the rules.

## Procedure

1. Write down the question and what number would answer it, before touching anything.
2. Old commit in a worktree beside the new one. Same part, same `--rows`, same window. The `same` column must match, or the two did not play the same fight.
3. Read `1% low`, `0.1% low`, `worst` and `stops` before `average`. FPS of a picture drawn at 360 rows is not 1080p: always say the rows.
4. One change at a time. `--warm=no` shows what preparing effects while loading saves; `--salt=N` gives the driver shaders it has not seen.
5. Report: commit, machine, rows, seconds, and what was not run.

## What cost us before

- **The first of its kind.** The card prepares an effect when it first appears: 84 to 103 ms on the road. `ValeView._warm` shows one speck of each while
  loading. A new shader, or a new vertex layout for an old one, goes in there.
- Sounds read from disk on first use: read them while loading.
- One node for each enemy part. Parts go in a MultiMesh for each kind of part (`FoeRig`), so ten enemies cost the draws of one.
- A light for each enemy. Keep a small fixed number and give them to the nearest (`FoeRig.LIGHTS`), without shadows.
- Searching every foe from every foe. `sim.around(at, r)` and a few looks a second (`FoeCircle` thinks each 12 ticks).

## Passes when

- the rules stay under 1 ms a tick against ten, worst case included, on this container, or the report says why not;
- no new stop in `.stops.csv` says "something drawn for the first time" outside loading;
- the 1% low is not worse than the commit before by more than 5%, over at least three runs;
- the report names what was not measured on Windows.
