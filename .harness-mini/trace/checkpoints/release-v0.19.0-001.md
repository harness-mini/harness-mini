---
plan: release-v0.19.0
seq: 001
stage: done
ctx_pct_at_checkpoint: unknown
prev: none
---
## Done
- Confirmed PR #117 merged into main at 7a686574c77fe8b516a27a0d9890373cf8967c7a.
- Release gate ran the full suite successfully before generating the VERSION/CHANGELOG-only release commit 474685739791cc29ae6ea3560203e96e573bf7d3.
- Pushed the release commit and v0.19.0 tag atomically to origin; verified both remote refs pointed to that release commit at publication.
- Published and verified https://github.com/harness-mini/harness-mini/releases/tag/v0.19.0 (not draft, not prerelease).
## Now
- Release publication is complete; commit this audit record and deferred helper-root finding.
## Next (resume here)
- No release work remains. Installed projects can use harness.sh update to pick up v0.19.0.
## Task state
- Acceptance: version, changelog, tag, remote publication and GitHub Release verified
- Footprint:
  - VERSION:1-1::DONE
  - CHANGELOG.md:8-18::DONE
- Last green: release command full-suite gate passed; no optional hook stamp
- Open issues: default checkpoint-guard root finding recorded in garden-backlog.md
## Decisions
- MINOR release for the portable stdin estimator and coding subtask feedback.
- Used the source release script with --no-push --no-gh, then explicitly pushed main/tag and published through gh to avoid the feature branch's default upstream.
- Kept the existing unrelated v0.15.0 local tag intact after a tags-fetch conflict; refreshed main without tags and verified the new tag separately.
## Open questions / blockers
- None for publication. The helper default-root issue is deferred; explicit HARNESS_ROOT selects the correct checkout.
