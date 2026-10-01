---
name: review-slice
description: Use when a slice's implementation is done and must be checked for business criteria, OWASP, and docs before the next slice.
---

# Review slice

## Overview

Three required passes. The implementer does not self-approve. If the host can spawn subagents, dispatch `agents/reviewer.md` and `agents/security-auditor.md` as separate children; otherwise play both roles in this session after a deliberate context switch (re-read the diff as if you did not write it).

Also load `requesting-code-review` for spec/quality structure.

Checklists: `references/owasp-web.md`, `references/owasp-api.md`.

## Passes

1. **Business** — every acceptance criterion in the slice’s `tN-*.md` and `design.md` is met by the diff. Missing criterion = open issue.
2. **OWASP** — run both checklists. Skip an item only with a one-line reason. Cite `file:line`. No evidence = no finding.
3. **Docs** — public interfaces, README/AGENTS test commands, and `changes/<id>/` task status match the code.

## Gate

Present findings. **Wait for the user** before the next slice.

- Issues found: fix (or user `wontfix`), re-review, then ledger `done`
- Clean: ledger slice `status: done`

**REQUIRED SUB-SKILL:** `verification-before-completion` before claiming the slice is done.
