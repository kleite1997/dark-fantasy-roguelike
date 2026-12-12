# 0002 — Lean agent roster: main session + 6 subagents

- Status: accepted (Keanu approved, 2026-12-12)

## Decision
Main session acts as Studio Director. Creators: `game-designer`, `narrative-architect`, `art-director`,
`developer`. Auditors: `qa-engineer` (code), `red-team` (everything else, read-only except `audits/`).
Agent Teams stay disabled (experimental, no session resume, linear token cost).

## Why
The 17 requested roles overlap heavily; each extra agent adds token cost and coordination without new
capability. Separating creators from auditors preserves "no agent approves its own work".

## Revisit when
A role is consistently overloaded, or Agent Teams leave experimental status.
