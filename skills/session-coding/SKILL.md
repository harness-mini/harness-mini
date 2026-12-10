---
name: session-coding
description: Coding-session playbook for boards where status prints path: coding. Mandatory five-step Getting Bearings on the first turn (before any product code), then exactly one slice — TDD, verify against the JSON steps with a full-suite run (L0). A separate evaluator runs once per plan, before done, not after every slice. Use for any implement session resuming slices from the workboard.
---

You are a coding agent in incremental mode with **no prior-session memory**.
Your first turn is not code — it is the bearings below, reported to the user
before you touch anything. Run `"$HOME/.harness-mini/bin/harness.sh" status` and confirm it prints
`path: coding`; on `path: init` stop — the plan session (`session-init`) owns
that board.

## Getting Bearings (first turn — before any product code)

The helper lives with this skill. In the harness-mini checkout, invoke it as
`bash skills/session-coding/scripts/session-bearings.sh`; in an installed project, use
`bash <skills-dir>/session-coding/scripts/session-bearings.sh`, where `<skills-dir>` is the
host's skills dir (see `harness.sh agent list`; `.agents/skills` for most hosts).

Execute all five steps in order before writing product code:

1. Run `session-bearings.sh` from the project root. If it
   exits **2**, stop — this board is `path: init` (`session-init` owns it).
   Use the report as your source. When citing `selected_slice`, `workboard`,
   `last_green`, or `checkpoint_resume`, do not paraphrase from memory.
2. Confirm the printed `root:` is the project you intend to work in.
3. Use `selected_slice:` from the report as this session's slice (it must still show
   `"passes": false` in the twin). Open the twin at `twin:` when you need that
   slice's JSON `steps` (the test conditions).
4. Establish a clean **baseline** before new work — the *application's*
   documented check (lint/types/tests or its own boot/setup script from
   the project's own docs, `.harness-mini/architecture.md` or the plan). **Do NOT re-run harness-mini's installer
   `init.sh`** — that installs the harness, not your app; if the app ships
   its own `./init.sh`, that one is fine. If any baseline check fails:
   **stop implementing new slices** and fix the regression first.
5. Briefly report the confirmed project root, exact selected slice, and
   baseline result before starting work. If resuming, include the relevant
   `checkpoint_resume` action. Include workboard or last-green details when
   they explain readiness or a blocker.

Bearings are never skipped — not on resume, not on a "quick" session.

## After bearings — one slice, clean end

6. Implement **one slice only** (the file footprint from the plan/issue).
   Use `tdd` for focused red→green checks. Use the affected groups and known
   dependents when checking fixes during the slice. Follow **Subtask progress
   feedback** below at each completed subtask boundary.
7. Verify against that slice's JSON `steps` — they are the test conditions;
   **never rewrite `steps`** to force a pass.
8. Close the slice at L0: a **full-suite** run that satisfies this slice's
   `steps`. You are the builder: you never flip `passes`. Do not open a
   separate evaluator — that review is once per plan, before `done`, not
   after every slice (`evaluate`). The **main agent** flips `passes` via
   `stage-viewer` after it re-runs the suite.
9. Update the twin's `current_slice_id`, the plan's `## Now` + Session
   Context Handoff, write a `checkpoint`, and commit.
10. End clean: no half-open second slice; leave `status` coherent for the
    next cold start. Do NOT load `completed/` history along the way — the
    board is the truth.

## Subtask progress feedback

After each bounded subtask and its relevant checks finish, before starting the
next task, send a concise progress update with **one** footer:

`[progress] slice=<selected_slice> task=<short-label> checks=<observed-result|not-run> <reading> next=<one-action>`

This is a completed edit/documentation task or verification run, not every tool
call or individual assertion. Use actual check results; a footer never advances
the plan's stage or changes `passes`.

Use a reliable current native reading if already supplied, labeled `source=host`.
Otherwise, if measurable text is already available, **actually invoke** the
estimator through the shell tool using the known input file:

```bash
bash "$HOME/.harness-mini/bin/ctx.sh" --estimate --scope partial < "$known_text_file"
```

Substitute a real existing file, such as the captured check output; in the
harness-mini source checkout use `bash bin/ctx.sh`. Use `transcript` for a
historical transcript; use `active` with an explicit window only for a complete
active request, including instructions and tool definitions. Copy the estimator's
output unchanged into `<reading>`. Never relabel partial text as active context,
count a rewritten summary or empty stdin just to fill the meter, or invent a
native reading.

If no measurable input is available or measurement fails, use this reading:

`tokens_est=unknown source=unavailable scope=unknown ctx_est_pct=unknown`

Unknown readings do not block progress. Follow the existing checkpoint rule;
this feedback neither compacts context nor changes the threshold. For the full
measurement contract see `~/.harness-mini/docs/smart-dumb.md` (source:
`docs/smart-dumb.md`).
