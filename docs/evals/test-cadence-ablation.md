# Test cadence ablation

[Experiment #109](https://github.com/harness-mini/harness-mini/issues/109) · [Pilot protocol #107](https://github.com/harness-mini/harness-mini/issues/107)

## Offline results

Measured locally on a clean source archive of `4d24bc152f51d68cd9d2ad50aec4383cc9279905`. No model calls were made. The archive lacks Git refs, so the suite skipped the v0.12.1 migration fixture. Timings are single-process elapsed measurements on this host.

| Check | Clean snapshot | With mutated stamp path |
| --- | --- | --- |
| `bash tests/run.sh ctx-hook` | Median 0.41 s across three runs, 7 passed | 0.44 s, 7 passed |
| `bash tests/run.sh ctx-hook ctx-hook-last-green` | — | 0.59 s, 11 passed and 2 failed |
| `bash tests/run.sh` | 108.55 s, 963 passed | 117.55 s, 960 passed and 3 failed |

The mutation changed only the output filename from `last-green.txt` to `last_green.txt`. The mapped groups caught failures in stamp creation and content. The full command also caught a failure in the runtime-directory integration. In a separate temporary Git repository, `tests/affected.sh` selected both mapped groups for the mutation before and after committing it. The mapping check passed and an unmapped intent-to-add path selected `all`.

On this snapshot, replacing one intermediate full run with the mapped check could avoid about 108 seconds of test execution. This is not an end-to-end agent timing or evidence that all cross-module regressions are covered.

## Proposed live pilot

Use two source-based tasks, each with two prewritten slices and independent final checks.

| Task | Slice 1 | Slice 2 | Independent acceptance |
| --- | --- | --- | --- |
| Stamp handoff | Make `ctx-hook.sh` optionally append a short test-run label to its existing last-green stamp. | Show the optional label in session bearings while preserving the legacy display for old stamps. | Old and new stamps use the same path, failed tests do not stamp, and a fresh process can consume both formats. |
| Workboard output | Add an opt-in output field to `status` for the selected slice, derived from its existing workboard selection. | Make the bearings entry point display that field while preserving its current fallback on an unavailable workboard. | Pending, all-green and malformed workboards retain expected routing and parse correctly. Missing opt-in leaves the legacy output intact. |

Run one paired trial per task, four logical trials total. Use full-suite first for the stamp task and affected-groups first for the workboard task. Keep model, SDK, account within each pair, task snapshot, slice boundaries, checkpoint cadence and the starting baseline identical. The control runs full after each slice. The candidate runs the slice acceptance and the affected groups after slice one, then runs full after slice two. For two-slice plans the final full run is shared by the policy and final acceptance. Run hidden acceptance independently for both arms.

Use `tests/affected.sh <slice-start-revision>` on the complete slice diff. Before selection, include new files in the diff via intent-to-add. Fall back to full for errors, unmapped changes, or an empty selection when files changed. Record selected groups, test commands and time, first discovery of each regression, allowance for repairs, independent acceptance, total elapsed time and SDK usage. Treat infrastructure failures separately.

Before live execution, pin both actual fixtures in Git clones with migration tags, freeze hidden checks outside agent workspaces, verify each grader against the starting state and a passing reference, and dry-run the policy driver without a model. Stop on an acceptance regression in the candidate. Approximate model budget for the four runs is 630,000 SDK-reported tokens based on #108. Live model calls require explicit approval.

## Live pilot results

Four trials started on the pinned checkout using Qwen4-Max, Claude Agent SDK
0.3.337, and one realtime Alibaba Cloud account. The tagged baseline passed all
1,023 checks in 156.71 seconds. Both arms used fresh sessions between slices.
The initial trial had a 350,000-token cap and the remaining three had a
400,000-token cap. SDK usage included cache reads and could exceed the limit
before the final usage report reached the runner.

| Task and arm | SDK tokens | Midpoint suite | Final result |
| --- | ---: | --- | --- |
| Stamp full | 366,353 | Full, 131.56 s, pass | Budget stop after both commits. Independent and full verification of the existing result passed afterward, full in 134.36 s. |
| Stamp affected | 399,269 | 49 checks, 1.23 s, pass | Independent acceptance passed. Full suite passed in 138.86 s. |
| Workboard affected | 533,430 | Not reached | Budget stop after slice one. Independent midpoint check subsequently failed on the existing commit. |
| Workboard full | 493,103 | Not reached | SDK turn and token limits reached in slice one. No slice commit. |

Total reported usage was 1,792,155 tokens. In an offline replay on the exact
Stamp control midpoint commit, the affected suite passed in 1.09 seconds.
The pilot used an external mapping for the required root-level HANDOFF.md
artifact to select checkpoint checks alongside the source-file checks.
Unmapped product files still select the full suite.

**Decision:** Keep the current full-suite default. The per-slice test execution
savings are clear on this repository (about 130 seconds for the Stamp midpoint),
but there were no complete, protocol-matched pairs. The two Workboard runs
stopped before exercising the policy difference, and their outcomes do not
measure its effect. The Stamp pair supports feasibility, with the control's
post-budget verification and different token cap recorded above. A further
pilot should first calibrate a reliable pre-request usage guard and clarify the
Workboard output contract for unavailable selections.
