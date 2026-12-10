---
plan: subtask-progress-feedback
seq: 0069
stage: done
owner: main
mode: quick
eval: L1
---
# Subtask progress feedback — quick mode

## Problem
The portable estimator is available but the coding workflow does not require agents to use it and report a reading at completed subtask boundaries.

## Acceptance criteria
- [x] Coding session instructions require a single progress footer after a bounded subtask and its relevant checks, before the next task, with slice/task/check evidence and next action.
- [x] With available text the model actually invokes ctx.sh --estimate and preserves its source/scope/unknown semantics; absent input or a failed reading produces explicit unknown values, never fabricated occupancy.
- [x] Independent generators follow the same canonical instructions without gaining stage/pass authority; docs explain invocation and feedback.
- [x] session.sh injects the feedback rule, executable estimate command and unknown fallback in both stdout and host-command modes; focused and complete suites pass.
- [x] A separate L1 reviewer validates the instructions against partial-input and unavailable-input scenarios.

## The change
One slice: update skills/session-coding/SKILL.md, agents/generator.md, docs/smart-dumb.md and the existing session-runner integration test. Reuse existing CLI and delivery; no new hook, runtime or command.

## Now
Implementation, documentation, full regression suite, L1 review, checkpoint and scoped garden sweep are complete. No slice work remains.

## Evidence
- Selected-group baseline exposed shared-fixture dependencies; moved existing session factories to common setup and made the global skill fixture explicit. Baseline then passed 94/94.
- RED: session-runner delivery checks failed 6 assertions (20 passed).
- GREEN: `bash tests/run.sh session-coding-skill session-bearings session-runner ctx` passed 100/100.
- Main-agent pilot: invoked ctx.sh on the captured focused-test log and copied the partial reading into the user progress footer.
- Full regression: `bash tests/run.sh` — 1059 passed, 0 failed, exit 0.
- Independent L1 reviewer: partial input, unavailable input, failed measurement and generator authority scenarios passed; verdict recorded in trace/evals/subtask-progress-feedback-001.md.
- Scoped garden sweep found no new drift; cadence reset at 28 checkpoints and the existing configuration-layering backlog item remains open.

## Session Context Handoff
**Last Updated**: 2026-12-10
**Completed Work**: Coding and generator feedback instructions, documentation, six delivery integration assertions, standalone fixture repair, full-suite verification and L1 scenario review.
**Current Blockers / Risks**: Instructions can require reporting, but cannot expose host-hidden context. Missing measurements must stay unknown.

## Decisions
- This is a document-first integration in the existing session flow. Keep feedback at meaningful subtask boundaries, not after every tool call.
- L1 reviews the behavioral instruction; integration tests verify delivery, not LLM compliance.
- 2026-12-10: implement → evaluate → checkpoint; main records slice-001 passing after 1059/1059 regression assertions and the independent L1 verdict.
- 2026-12-10: checkpoint → done after the checkpoint was written and linted; archive both twins together.
