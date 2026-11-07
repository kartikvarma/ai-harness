---
name: review-slice
description: Use when a slice's implementation is done and must be checked for business criteria, OWASP, docs, and ponytail over-engineering before the next slice.
---

# Review slice

## Overview

Four required passes. The four passes stay a slow call. The implementer does not self-approve. Do not store `review-slice`, `owasp-web`, `owasp-api`, or `ponytail-review` as a decision action. When the user accepts the review and a stored row is eligible, set status to `done` from that row. A requested fix returns to `implement-slice`. If the host can spawn subagents, dispatch `agents/reviewer.md` and `agents/security-auditor.md` in parallel. Otherwise play reviewer, then security-auditor, in this session after a deliberate context switch (re-read the diff as if you did not write it).

The reviewer follows `agents/reviewer.md`, which loads `ponytail-review`. Do not load `ponytail-review` a second time. It hunts complexity only. It does not replace the business, OWASP, or docs passes, and it does not apply fixes.

Checklists: `references/owasp-web.md`, `references/owasp-api.md`.

## Passes

1. **Business** — every acceptance criterion is met by the diff. On the full tier the criteria are in the slice’s `tN-*.md` and `design.md`. On the small tier they are in `design.md`. Missing criterion = open issue.
2. **OWASP** — run both checklists. Skip an item only with a one-line reason. Cite `file:line`. No evidence = no finding.
3. **Docs** — public interfaces, README/AGENTS test commands, and any `changes/<id>/` task status match the code.
4. **Ponytail** — run `ponytail-review` on this slice’s diff. One line per finding, then `net: -<N> lines possible.` or `Lean already. Ship.` A single smoke test or `assert` self-check is the minimum, not bloat. Correctness and security stay on passes 1 and 2.

## Gate

Present findings. **Wait for the user** before the next slice.

- Issues found: fix (or user `wontfix`), re-review, then ledger `done`
- Clean: ledger slice `status: done`

**REQUIRED SUB-SKILL:** `verification-before-completion` before claiming the slice is done.
