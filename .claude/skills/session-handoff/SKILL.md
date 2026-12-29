---
name: session-handoff
description: Saves where a piece of work stands so another session can go on without the chat, and closes a phase with a short retrospective. Use when wrapping up, before a long run or a context compaction, after a decision by Keanu, and at the end of a phase.
disable-model-invocation: false
---
# Handing over

Goal: a new session that reads only `CLAUDE.md` and one state file can go on.

## The state file
One file per piece of work, in project memory (`/channel_private/<work>.md`), under 4 KB. **Rewrite it, do not add to it**: it says how things
are now. What is no longer true goes away; git, ADRs and audits keep the history. Never write "NEWEST" beside something older: replace the older one.

```
Goal:        what Keanu wants, in one or two sentences, with the id of his message
Decided:     his decisions that bind this work, newest wins; marked "his" or "my reading"
Now:         what exists, where (branch, folder, flag to try it)
Commit:      the one everything below was measured on, pushed
Checked:     command and result; audit file; second look done or not
Open:        faults (KI ids), what was not run, what waits for him
Next:        one step, concrete enough to begin without asking
```

Local sessions cannot reach project memory: they write the same seven lines under their work's heading in `STATE.md`.

## Steps
1. `git status`, then commit and push. Work that is not pushed does not exist for anyone else.
2. Rewrite the state file. Every claim under "Checked" has a command, a file or a film behind it.
3. Put what will outlive the work where it belongs (`docs/INDEX.md` says where): a decision that is costly to reverse in a new ADR, a fault in
   `KNOWN_ISSUES.md`, something Keanu approved in `docs/APPROVED.md`, a way of working in the skill of that system.
4. `python tools/check_workflow.py`.

## Who writes STATE.md
Only the thread that makes the joint version, once per joint version: at most 80 lines, the seven fields for the whole game and one line per
piece of work. Older text moves to `docs/production/history.md`.

## At the end of a phase: retrospective
At most one page, `docs/production/retros/YYYY-MM-DD.md`, from evidence (audits, git log, his messages), not from memory:
what worked; what failed; where time and tokens went; which instruction was not followed and why; which fault came back; what changes now.
Every "what changes" ends as an edit to a skill, a rule, a test or a script in the same commit. If it changes nothing, leave it out.
A lesson goes into a skill only if it was seen twice or cost a day.
