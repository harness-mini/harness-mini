# Startup baseline ablation

[Experiment #110](https://github.com/harness-mini/harness-mini/issues/110) · [Pilot #107](https://github.com/harness-mini/harness-mini/issues/107)

**Decision:** Keep the startup baseline check. This offline probe does not warrant a live agent A/B.

## Offline probe

On a disposable Git checkout of `7aa184b283f11658647b0d7088539f3ca4c2d601`, used `bash tests/run.sh ctx-hook ctx-hook-last-green` as the application check. The simulated regression writes `last_green.txt` where consumers expect `last-green.txt`. A documentation-only edit represents an unrelated slice. No model calls were made.

| Scenario | Startup check | Final check |
| --- | --- | --- |
| Clean start and unrelated edit | Pass, median 0.57 s over three runs | Pass, 0.52 s |
| Pre-existing regression followed by unrelated edit | Fail, 0.59 s | Fail, 0.52 s |
| Clean start followed by an edit introducing the regression | Pass, 0.63 s | Fail, 0.52 s |

The two red final runs report the same failing assertions. The startup check provides the evidence needed to tell which failure predated the edit. An existing `last-green.txt` still matched the current Git revision after an uncommitted regression turned the check red. Revision equality alone cannot validate the working tree, test command, or execution environment.

## Pilot disposition

- **#108:** Completed. Keep one slice per session as the default.
- **#109:** Decision reached for this pilot. PR #114 adopted affected checks in the inner loop and retained full verification at slice close. The trial did not validate moving all full checks to plan completion.
- **#110:** Decision reached from the offline probe. Keep the baseline check.
- **#111:** Deferred. The automatic hook reminder was removed, but the documented threshold policy still exists. A usable experiment needs a long task and a host that can observe and control reset or compaction.
- **#112:** Offline check complete. A real helper report for a pending slice
  with a checkpoint and last-green record had 15 lines and 581 bytes. A compact
  projection kept the exact root, path, selected slice, and resume action and
  added a baseline status slot. It used 5 lines and 134 bytes, about 77% fewer
  bytes. This measures output size, not tokenizer usage or agent compliance.
  The skill keeps all five checks and asks for a concise readiness report.

Archive #107 once the remaining items have a recorded outcome or are explicitly deferred. Do not report deferred items as completed experiments.
