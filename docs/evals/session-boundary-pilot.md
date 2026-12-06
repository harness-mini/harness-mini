# Session-boundary ablation pilot

**Decision, 2026-12-06:** Retain one slice per coding session as the default. The continuous-session variant completed the tasks, but this pilot did not show a reliable efficiency improvement. [Experiment #108](https://github.com/harness-mini/harness-mini/issues/108) · [Pilot protocol #107](https://github.com/harness-mini/harness-mini/issues/107)

## Design

The pilot paired two workflow variants on five purpose-built shell fixtures, with two rounds and reversed arm order in round two. Arm A opened a new session after each slice. Arm B could continue in the same session. Both retained a fixed slice board, per-slice verification and committed handoff, and independent final shell acceptance. S5 imposed a fresh session in both arms at the same durable checkpoint after slice one.

Runs used `qwen4-max` via Alibaba Cloud's realtime Anthropic-compatible endpoint, Claude Agent SDK `0.3.337`, and local SDK sandboxing with separate workspaces. The experimental runner lived in the separate eval-research workspace. Token totals include input, output, cache creation and cache reads, and do not estimate provider billing.

## Results

All 20 logical trials passed independent final acceptance; all four S5 trials resumed successfully. Total SDK-reported usage was 3,145,390 tokens.

| Round | Task | A tokens | B tokens | A elapsed (s) | B elapsed (s) | Use in efficiency comparison |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| 1 | S1 config and CLI | 159,888 | 168,776 | 85.1 | 105.6 | Yes |
| 1 | S2 status fields | 145,210 | 146,075 | 68.7 | 69.7 | Yes |
| 1 | S3 shared resolver | 154,302 | 241,299 | 72.3 | 143.7 | Yes |
| 1 | S4 slice selection | 140,724 | 152,533 | 69.0 | 71.6 | Quota interruption and slot switch in B |
| 1 | S5 checkpoint metadata | 159,568 | 156,491 | 93.5 | 77.3 | Scheduled fresh session in both arms |
| 2 | S1 config and CLI | 150,406 | 131,378 | 67.1 | 53.9 | Yes |
| 2 | S2 status fields | 158,323 | 122,168 | 65.4 | 60.7 | Quota interruption and slot switch in B |
| 2 | S3 shared resolver | 201,785 | 192,253 | — | 99.8 | Grader interruption in A |
| 2 | S4 slice selection | 165,633 | 108,988 | 73.8 | 43.7 | Yes |
| 2 | S5 checkpoint metadata | 145,952 | 143,638 | 72.0 | 76.1 | Scheduled fresh session in both arms |

The five uninterrupted efficiency pairs total 775,439 tokens and 366.9 seconds for A, and 796,516 tokens and 416.7 seconds for B. Relative to A, B used **2.7% more tokens** and **13.5% more elapsed time**. B improved both metrics in two pairs. S1 changed direction between rounds, and first-round S3 accounted for most of the aggregate slowdown.

Two quota interruptions recovered in the original trial workspace and budget using another credential slot. The second-round S3 grader initially rejected a valid implementation because a substitute script lacked execute permission. The corrected grader accepted the existing first slice, and the second slice completed under the same trial ID. The affected pairs remain in the acceptance count and are excluded from the efficiency comparison.

## Interpretation

The fixtures establish that both policies can complete these small tasks and that a committed handoff supports cold recovery. They provide a limited, model- and host-specific estimate of the efficiency of the two workflows. S5 measures recovery, and the small efficiency sample does not establish non-inferiority or generalize to larger tasks. Revisit the default when a new model or host justifies rerunning a larger sample.
