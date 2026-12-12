---
name: session-handoff
description: Updates STATE.md, BACKLOG.md and ADRs at the end of a work session so the next session can resume without chat history. Use when wrapping up, before a context compaction, or when the Stop hook reminds you.
disable-model-invocation: false
---
# Session handoff

Goal: a fresh session that reads only `CLAUDE.md` and `STATE.md` can continue the work.

Steps:
1. Run `git status` and `git log --oneline -10` to see what actually changed.
2. Update `STATE.md`:
   - `_Last updated:` date and who.
   - Current phase.
   - Last validated checkpoint: what passed, which audit/test proves it (link the file in `audits/` or
     paste the test command). If nothing was validated, write "none this session".
   - Next steps in dependency order (max 7).
   - Open decisions that need Keanu.
   - Known issues, each with a reproduction or a link.
3. Move finished items out of `BACKLOG.md`; add new ones under the right heading.
4. If a costly-to-reverse decision was made, add an ADR in `docs/decisions/` (next number, never edit old ADRs;
   supersede them instead).
5. Commit with a message starting `chore(state):`.

Quality check before finishing:
- [ ] No claim in STATE.md lacks evidence (file, test output or audit).
- [ ] Next step 1 is concrete enough to start without asking.
- [ ] STATE.md stays under ~80 lines; detail belongs in docs/.
