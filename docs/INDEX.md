# Where things are

One row per subject, one owner file per subject. Open only what the task touches. If two files disagree, the one named here wins.

**Joint branch (the newest whole game): `claude/project-thread-py52qx`.** Rows marked (joint) or (PR 21) are not on `main` yet.
Read one without switching branch: `git show origin/claude/project-thread-py52qx:<path>`.

| Subject | File | Open it when |
| --- | --- | --- |
| What Keanu has approved | `docs/APPROVED.md` | before changing anything he has seen |
| Where the work stands | project memory, one file per piece of work; local sessions: `docs/production/state/`, `STATE.md` (joint) | starting or resuming |
| What comes next | `docs/production/roadmap.md` | choosing the next piece of work |
| When something is good enough | `docs/production/quality-bar.md` | writing acceptance criteria, auditing |
| How we work, step by step | skill `ship-feature` | any feature above a trivial fix |
| Ending a session or a phase | skill `session-handoff`; `docs/production/retros/` | wrapping up |
| Structure of the code | `docs/tech/architecture.md` | adding a system, looking for who owns what |
| Decisions and their reasons | `docs/decisions/` (joint up to 0022, PR 21 has 0023) | touching what one decided; 0015 to 0023 are the current game |
| Known faults | `KNOWN_ISSUES.md` (joint) | before reporting or fixing a fault |
| Story bible, laws, characters, endings | `docs/narrative/README.md` (PR 21) | any text, place, name or event |
| Chronology | `docs/narrative/timeline.md` (PR 21), the only owner of dates | any date or order of events |
| Creative vision, pillars, refusals | `VISION.md`, `PILLARS.md`, `ANTI_GOALS.md` | `VISION.md` still describes the tactical game; Keanu decides |

## Systems of the game

| System | How it works and how to test it (skill) | Why it is so (ADR) |
| --- | --- | --- |
| Skills, ultimates, skill tree | `combat-bodies` (joint) | 0015, 0019, 0022 |
| Guard and parry | `attack-timing-and-reach` (joint) | 0016 |
| Combos | `combat-bodies`, `attack-timing-and-reach` (joint) | 0017 |
| Reach, damage where the iron passes | `attack-timing-and-reach` (joint) | 0018 |
| Enemies as a group | `enemy-combat-ai` (joint) | 0020, 0021 |
| Walks, gallop, turns, leap, skeleton | `walk-and-skeleton`, with `references/architecture.md` | |
| Limbs and weapon out of the body | `body-clearance` (joint) | |
| Walls, crowds, camera | `walls-and-camera` (joint) | |
| Impacts and hit stop | `game-feel`, `references/impact-frames.md` (joint) | |
| Frame rate and stops | `performance-profiling` (joint) | |
| Studying another game | `behavioral-game-analysis` (joint) | |

## Who does what
Threads create, with the skill of the system. Only the audits are separate agents, because an auditor must not be the author.

| Need | Use |
| --- | --- |
| Architecture, gameplay code | the thread + `docs/tech/architecture.md` |
| Procedural animation, creature biomechanics | the thread + `walk-and-skeleton`, `body-clearance` |
| Combat design, enemy AI | the thread + `attack-timing-and-reach`, `enemy-combat-ai` |
| Narrative | the thread + `docs/narrative/README.md`; agent `narrative-architect` only to draft long text apart |
| World design | nothing yet; write a skill when the second region is built, from what the first one taught |
| Performance | the thread + `performance-profiling`; numbers count only from Keanu's PC |
| Quality assurance, code review | agent `qa-engineer`; `/code-review` for a small diff |
| Story, plans, art, workflow | agent `red-team` |

## Older work, kept for reference
Tactical variants (`docs/design/combat-variants.md`), Seris and her art (`docs/art/`, skills `pixel-look`, `pixel-art-sprites`,
`art-consistency`), Horde Lab, milestones M0 to M4 (`docs/production/milestones.md`). Do not load these for work on VAELORN.
