---
name: vertical-slice
description: Use when a design is approved and work must be split into implementable slices in one project or across workspace repos.
---

# Vertical slice

## Overview

Full tier only. The small tier does not call this skill. Turn an approved design into named slices with interfaces and a PR policy. Do not implement here.

Rules: `references/vertical-slicing.md`. Ledger schema: `references/changes.schema.md`.

## Procedure

1. Read `changes/<id>/design.md` and `workspace.yml` if present.

2. Propose slices. Each slice has: `id`, title, `interfaces[]`, optional `repo`, and tasks that are demonstrable without later slices.

3. **GATE — PR policy.** Ask once: `one_slice_one_pr` (each slice is a testable commit and PR) or `batched` (multiple slices in one PR). Do not assume.

4. **GATE — slice plan.** Show the slice list, interfaces, repo assignment, and dependencies. Wait for approval.

5. Call `changes-ledger` to write `changes/<id>/plan.md`, fill `pr_policy` and `slices`, and create `tN-*.md` files.

6. Stop. Implementation is `implement-slice`.

No-person mode: PR policy is `one_slice_one_pr` and the slice plan is written without waiting (`references/no-person-mode.md`).
