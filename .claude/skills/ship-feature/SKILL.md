---
name: ship-feature
description: >
  The way a feature goes from Keanu's words to something he can judge: goal, systems touched, decisions, acceptance criteria, tests, small
  steps, independent audit, fixes, second look, evidence. Use at the start of any work above a trivial fix, and when asking for or
  answering an audit. Not for ending a session (`session-handoff`).
---

# From his words to his verdict

Scale it: T1 fits in a few lines of your state file; T2 and T3 use all of it. No spec document of its own unless Keanu asks for one.

## Before code: the brief, at most 15 lines, in the state file of this work (project memory)
1. **Goal**, in his words, with the link to his message.
2. **Touches**: systems and files. Is another thread changing them? Ask it first.
3. **Already decided**: rows of `docs/APPROVED.md` and ADRs that bind this. If the goal breaks one, ask him before building.
4. **Done when**: 3 to 7 checks that can fail, each with its test, tool or film. Take them from `docs/production/quality-bar.md`.
5. **Tier** (CLAUDE.md) and **what stays out**.

A trial goes behind a flag (`--sin=a`) or in a scene of its own, and what the game has now stays the default.

## Building
- Write the check first where the thing can be measured, and see it fail.
- One change, one commit. Push before every long run.
- While fixing, run only the suites you touch (`--only=`). Run everything once, before the audit.

## Four faults our audits keep finding (17 audits of 27 to 29 December 2026)
Look for these yourself before asking anyone else:
1. **A test that cannot fail**, or a rule with no test (13 of 17). Break the rule on purpose in a scratch copy: something must go red.
   A `*_audit` that ends with a bare `quit()` never fails; if it guards something approved, give it a limit and an exit code.
2. **State the replay cannot see** (5 of 17). Every new variable that decides something goes into `state_string()`.
3. **State that outlives its moment** (4 of 17). Clear it on death, rest, load, travel and change of body (`_fill`, `_stand_at`), and
   test one of those in the middle of the move.
4. **Fixes nobody looked at again** (at least 9 of 17). See below.

## Audit (T2 and T3)
Give the auditor: the commit range, the brief, the claims you make. Never what you think is weak only; ask for what you did not think of.
Code: agent `qa-engineer`. Story, plans, art, workflow: `red-team`. One auditor, one report in `audits/`.
Every finding needs a place (file and line, or passage), a severity, and evidence: a way to reproduce it, or the word "read".

Answer each finding in the report itself: fixed (commit, test), kept (why), or moved to `KNOWN_ISSUES.md` (id).

**Second look.** Critical, high and medium fixes go back to an independent agent, with the finding, the fix's diff and the test, and one
question: is it gone, and did it break anything beside it? Not a new audit. Its answer goes at the end of the same report.
If the second look finds something high, fix it and look once more; after that, ask Keanu instead of going round again.

## Evidence for Keanu
What changed, seen: film before and after, or a build. Then, in a line each: what was checked, what was **not**, what he has to decide.
It is finished when he says so, not when the tests pass. Then add the row to `docs/APPROVED.md`.
