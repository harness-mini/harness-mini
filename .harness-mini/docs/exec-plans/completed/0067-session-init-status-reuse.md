---
plan: 0067-session-init-status-reuse
seq: 0067
stage: done
owner: main
mode: full
eval: L0
---
# Reuse entry status in session-init

## Intake
- Delete-first pass: remove the second mandatory `harness.sh status` call from the session-init procedure; keep the entry gate as the single source of board state.
- Riskiest assumption: the entry-gate status output is available in the agent's current session context when `session-init` starts.

## Problem
The project entry gate already requires `harness.sh status`, but `session-init` asks the agent to run it again to confirm `path: init`. This duplicates a deterministic shell command on every init-path session and can waste time and tokens.

## PRD (run `to-prd`)
- Goal: have session-init consume the current session's entry-gate status and rerun status only when that output is unavailable or stale (project root or active workboard changed after the status run).
- Out of scope (deliberately deleted): changing harness behavior, adding status caching, changing other skills, or redesigning the lifecycle.

## Acceptance criteria
- [ ] `session-init` tells the agent to use the entry-gate status output to confirm `path: init` and to rerun status only when that output is missing or stale. (machine-check)
- [ ] The skill retains the existing `path: coding` handoff to `session-coding`. (machine-check)
- [ ] A targeted deterministic test covers the new reuse instruction and the fallback condition. (machine-check)

## Issues (run `to-issues`)
1. Update the session-init status confirmation contract and its deterministic assertions — failing test: `bash tests/run.sh session-init-skill` — layer: skill docs + tests — files: `skills/session-init/SKILL.md`, `tests/run.sh` — depends-on: none — done = targeted test green + criteria met

## Vertical slices (build order)
1. One documentation-and-assertion slice for the single status-reuse behavior.

## Parallel groups (after the skeleton passes evaluate)
- Sequential: #1

## Evaluation
- Tier: L0; all criteria are machine-checkable.

## Now (resume here)
- Slice verified, L0 verdict recorded, and final checkpoint linted; archive this completed plan.

## Next
- Implement the skill wording and regression assertions in coding stage.

## Session Context Handoff
**Last Updated**: 2026-11-30 (Session #1)
**Completed Work**: `session-init` now reuses entry-gate status unless missing/stale; focused tests and full suite passed.
**Current Blockers / Risks**: None. The project-local `.agents/skills` copy is a preserved local override; version-controlled source is `skills/session-init/SKILL.md`.

## Decisions log
- 2026-11-30: Use entry-gate status output as canonical; rerun only when missing/stale. The current session demonstrated the duplicate call; rationale follows Discussion #75's measured-efficiency rule.
- 2026-11-30: Intake recon confirms an existing harness-mini source repo and a single, documentation-only target; proceed to PRD without greenfield founder-check.
- 2026-11-30: Grilling resolved the freshness boundary from repository behavior: root/workboard changes after status make the output stale; otherwise the entry-gate output is reusable.
- 2026-11-30: PRD is machine-checkable and one file-overlapping issue maps to one slice; advance to issues.
- 2026-11-30: Slice #1 has one atomic testable issue and one targeted test command; advance to implement.
- 2026-11-30: L0 pass: targeted group 17/0, full suite 1021/0, and `git diff --check` clean; the main agent verified all acceptance criteria.
- 2026-11-30: Evaluation passed all 3 criteria at L0; proceed to checkpoint.
- 2026-11-30: Final checkpoint 002 written and linted; archive plan as done.
