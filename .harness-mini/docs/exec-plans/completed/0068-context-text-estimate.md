---
plan: context-text-estimate
seq: 0068
stage: done
owner: main
mode: quick
eval: L0
---
# Context text estimate — quick mode

## Problem
Agents need a portable, deterministic text estimate without host APIs or tokenizer dependencies. Partial text must not be reported as total active context.

## Acceptance criteria
- [x] `ctx.sh --estimate [--scope partial|transcript|active] [--window N]` counts stdin UTF-8 bytes, rounds bytes/4 up, and emits tokens_est/source/scope/ctx_est_pct. Default scope is partial.
- [x] Only active scope with an explicit positive window (flag or HARNESS_CTX_WINDOW) emits a numeric percentage; otherwise it reports unknown. Estimates are advisory (exit 0).
- [x] Invalid options/scopes/windows exit 64 without a reading. Existing numeric mode and its threshold exit codes remain compatible.
- [x] `docs/smart-dumb.md` documents examples, coverage, unknown fallback, UTF-8 heuristic limits, and explicit invocation.
- [x] Focused tests and the complete `bash tests/run.sh` suite pass.

## The change
One slice: extend bin/ctx.sh; extend the existing ctx test group and its runner-count expectation; document the mode in docs/smart-dumb.md. No host detection or new dependencies.

## Now
Implementation, documentation, L0 evaluation and checkpoint are complete. No further slice work remains.

## Evidence
- Baseline: `bash tests/run.sh ctx` — 8 passed, 0 failed.
- RED: new ctx estimate tests — 25 passed, 13 failed (unsupported --estimate).
- GREEN: `bash tests/run.sh ctx predictor-guard` — 45 passed, 0 failed.
- Full suite: `bash tests/run.sh` — 1053 passed, 0 failed, exit 0.
- Manual partial/active estimates and legacy threshold exits match the contract.
- L0 verdict: `.harness-mini/trace/evals/context-text-estimate-001.md`.

## Session Context Handoff
**Last Updated**: 2026-12-10
**Completed Work**: Portable stdin estimator, 30 new ctx assertions, documentation, and full-suite L0 verification.
**Current Blockers / Risks**: The command can only measure supplied text; it cannot inspect hidden host context.

## Decisions
- User approved implementation in the current session; use the harness quick path.
- Keep the numeric gate unchanged; the estimate mode succeeds independently of the checkpoint threshold.
- Retain existing ctx group mapping and update its fixed count self-test, keeping the production footprint to three files.
- 2026-12-10: implement → evaluate → checkpoint after a passing L0 verdict; main records slice-001 as passing.
- 2026-12-10: checkpoint → done; checkpoint written and linted, plan twins archived together.
