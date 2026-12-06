---
name: tdd
description: Implement code test-first via the red→green→refactor loop. Use in the implement stage for every issue. Never write implementation before a failing test; never refactor on red. The generator's core working rhythm.
---

Red → Green → Refactor. No step skipped, ever.

## The loop (one issue)
1. **RED** — write the smallest failing test that expresses the next bit of the
   issue's required behavior. Run it. Cite the runner's assertion name (or the
   exact failing line). Do not paraphrase the failure.
2. **GREEN** — write the minimum code to pass. No more. Run the test; confirm
   green. Resist building ahead of the test.
3. **REFACTOR** — only now, and only under green: clean up via the `refactor`
   skill (one named move at a time), re-running tests after each. Apply
   `clean-code` standards.
4. Repeat until the issue's "done" condition holds — see the per-criterion rule
   below. "Done" is *every acceptance criterion has its own test, gone red→green*,
   not "the tests I happened to write are green."

## Rules
- **Never** write production code without a failing test first.
- **On red, cite the runner's assertion name** or the exact failing line.
  A paraphrased "it failed for the right reason" does not count.
- **Never** refactor while any test is red — green is the safety net.
- **One red→green cycle per acceptance criterion.** When the issue/spec enumerates
  N criteria, each gets its **own** failing test first — even if code written for
  an earlier criterion already happens to satisfy it. A criterion with no test that
  went red is not done; it's untested behavior that passed by luck.
- Keep each cycle tiny: a cycle that needs a checkpoint mid-way was too big.
- **Use focused checks in the red→green loop.** Start with the group that
  contains the new assertion. Once it passes, run the groups for the slice
  diff (`bash tests/affected.sh <slice-start-rev>` then
  `bash tests/run.sh <group> ...`) and any known dependent checks missing
  from the map. Use the slice-start revision even after intermediate commits.
  For new files that should enter the slice, use `git add -N -- <path>` so
  the mapper sees them. Run the full suite if the mapper returns `all` or
  you cannot account for every changed path.
- Keep full-suite verification at the slice close and other required gates.
  Focused checks give earlier feedback while the slice is in progress.
- Trace transitions: `"$HOME/.harness-mini/bin/trace.sh" generator implement test result=red|green`.

## Discipline against false completion
A passing test you wrote is only as honest as the assertion. Prefer behavior
a later run can decide (the command, the assertion name, a file or JSON fact)
over self-referential assertions. The generator does not declare the issue
"done" — it reports that evidence. A separate evaluator runs once per plan,
not after this slice.

**The "it generalized" trap.** A clean implementation often satisfies criteria you
never tested — e.g. one regex passing all five of a slug spec after a single test.
Behavior-correct, coverage-blind: a later regression on the untested criteria sails
through. Lock each criterion in with its own red→green cycle so the safety net has no
holes. (This is exactly what the first real Cursor dogfood surfaced — see #29.)
