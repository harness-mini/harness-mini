---
plan: context-text-estimate
seq: 001
tier: L0
verdict: pass
criteria: 5/5
grader: main
---
## Evidence
- Stdin estimation and coverage output — PASS: `bash tests/run.sh ctx predictor-guard` reports 45 passed, 0 failed; ctx contributes 38 assertions. Tests cover byte rounding, UTF-8, empty input and trailing newlines.
- Active percentage requires explicit coverage/window — PASS: tests cover partial/transcript/active, missing window, environment window, decimal parsing, flag precedence and advisory exit 0 above the threshold.
- Invalid input and compatibility — PASS: invalid scopes/options/windows exit 64 without a reading; all 8 original numeric-mode assertions still pass. Manual `bash bin/ctx.sh 80000 200000` prints `40%` and exits 2.
- Documentation — PASS: docs/smart-dumb.md contains the new portable estimate section, command examples, invocation/coverage requirements, unknown fallback and heuristic/media limitations.
- Complete regression suite — PASS: `bash tests/run.sh` exits 0, with `Passed: 1053  Failed: 0`. `git diff --check` is clean.
- Manual command checks — PASS: `printf abcde | bash bin/ctx.sh --estimate` emits `tokens_est=2 source=bytes/4 scope=partial ctx_est_pct=unknown`; adding `--scope active --window 4` emits `ctx_est_pct=50` and exits 0.
