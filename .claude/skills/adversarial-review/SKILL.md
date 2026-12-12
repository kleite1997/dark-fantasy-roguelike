---
name: adversarial-review
description: Independent adversarial review of a document, plan, design or phase using expert lenses (creative, narrative, design, technical, economy, experience, production). Writes a report to audits/. Use after finishing any important deliverable.
argument-hint: "<target-path> [lenses]"
context: fork
agent: red-team
---
# Adversarial review

Target: $0
Lenses: $1 (if empty, choose the lenses that fit the target and say which you chose)

## Lenses and what to hunt
- **creative**: originality, single-image recognisability, coherence with pillars, reference pastiche.
- **narrative**: clichés (see `.claude/rules/narrative.md`), contradictions with `docs/narrative/canon/` and
  `timeline.md`, shallow characters, unprepared twists, weak motivations, convenient coincidences.
- **design**: redundant mechanics, irrelevant choices, dominant strategies, lack of mastery curve,
  mechanics without a pillar, replayability gaps, unfair randomness.
- **technical**: bugs, coupling, fragile architecture, save/load and data-versioning risks, security and
  dependency risks, maintainability.
- **economy**: imbalances, exploits, frustrating progression, manipulative patterns, hidden odds,
  pity math errors. Require simulation output; reject unsimulated claims.
- **experience**: readability in dark scenes, accessibility, unfair difficulty, unnecessary friction.
- **production**: scope creep, dangerous dependencies, unrealistic estimates, single points of failure
  (e.g. art pipeline).

## Procedure
1. Read the target fully, plus `CLAUDE.md` and any doc it depends on.
2. Note the author of the target (from git log or the doc). If you are the author, stop and say so.
3. For each lens, list findings. Each finding: file + passage, problem, why it matters, severity
   (critical/high/medium/low), suggested fix.
4. Write `audits/<phase>/<YYYY-MM-DD>-<target-name>.md` with:
   target, author, reviewer (red-team), lenses, findings table, verdict
   (pass / pass with fixes / fail — any open critical = fail).
5. Return a 5-line summary: verdict, count by severity, top 3 findings.

Do not invent findings to look thorough. "No serious issues found under lens X" is a valid result.
