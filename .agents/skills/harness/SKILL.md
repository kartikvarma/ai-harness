---
name: harness
description: Use when the user wants a new feature, a bug fix, or a new repository, or says /harness or asks for no-person mode. Also use at the start of work in a multi-repo workspace.
---

# Harness

## Overview

Product loop for features, bugs, and new repos. Name a tier, give the reason, and wait for one confirmation. On a small or full change, no implementation files, `changes/`, or `git init` before the design gate.

## Modes

- **Interactive** (default): every gate below waits for the user.
- **No-person**: only when the user asks for it. Read `references/no-person-mode.md`, send its one confirmation (tier, every step that will run, gate defaults, stop conditions), and write nothing until the user says yes. After that, gates use the defaults in that file, and stop conditions return to the user. Never merge, discard, or force-push.

## Tier

| Tier | Rule | Next |
|---|---|---|
| Trivial | No behavior change. Existing files only. A typo, a comment, or a local rename. | Make the edit. Run one `ponytail-review` on the diff. Stop. |
| Small | One git repo, one interface, and a pattern that already exists in that repo. | One message: the problem, a design of a few sentences, and the one slice. After approval, write `changes/<id>/design.md` and a one-slice ledger with `pr_policy: one_slice_one_pr`. No `plan.md` and no `tN` file. Acceptance criteria live in the design. Then `implement-slice` and one `review-slice`. |
| Full | Two repos, a new subsystem, an unclear fit, or the user says full. | The dispatch table below. |

A workspace change that touches two repos is full. `vertical-slice` runs only on the full tier.

## Load sets

Load only what the tier needs. Do not pre-load optional skills.

| Tier | Mandatory | Optional (load only when needed) |
|---|---|---|
| Trivial | Edit, then `ponytail-review` on the diff | — |
| Small | This skill → ledger after design gate → `ponytail` + `implement-slice` → `review-slice` | `test-driven-development` when the Testing contract requires a check; `using-git-worktrees` only when creating a worktree; `changes-ledger` when writing the ledger |
| Full | Dispatch phases below (including `ponytail` inside each implement) | Same optionals as small; `systematic-debugging` only for unexpected behavior; `finishing-a-development-branch` at finish |

## Dispatch

Full tier only.

| Phase | Skill | Gate |
|---|---|---|
| detect | `detect-workspace` | Confirm map if new/changed/`unknown` roles |
| explore | `brainstorming` (use `agents/explorer.md`) | Problem framing |
| design | continue `brainstorming` (use `agents/designer.md`) | Architecture — **first files allowed after this** |
| ledger | `changes-ledger` | — |
| slices | `vertical-slice` | Slice list + `pr_policy` |
| each slice | `implement-slice` (with `ponytail`) then `review-slice` | Review accepted |
| new repo | `new-repo` after design gate, then ledger → slices | — |
| finish | `finishing-a-development-branch` | User picks merge/PR/keep |

Bugs: if behavior is unexpected, run `systematic-debugging` during explore. A trivial typo is not a bug investigation.

## Paths

Write the approved design to `changes/<id>/design.md`. On the full tier, also write `changes/<id>/plan.md`. Do not write a spec or a plan anywhere else.

Pack-relative paths (`agents/`, `references/`, `templates/`, `scripts/`) resolve from the harness home. In a project install, that home is the directory that contains `AGENTS.md`. In a user install, it is the absolute path in the host instruction block. Do not look for those directories in the project being edited unless that project is the harness home.

## Subagents

If the host can spawn children, inject the matching file from `agents/` into the child prompt. Children cannot spawn children — keep orchestration in this session. If the host cannot spawn, play the role yourself. Dispatch `agents/reviewer.md` and `agents/security-auditor.md` in parallel.

## Red flags

| Excuse | Reality |
|---|---|
| "It's a small fix" | Name the tier. Trivial skips the design gate. Small and full do not. |
| "I'll add change.yml later" | On small and full, the ledger is created at the design gate, not at the end. |
| "OWASP doesn't apply" | Run the checklist; skip items with a one-line reason. |
| "I'll batch commits, it's faster" | 5–6 files or ask. `pr_policy` was already chosen. |
| "Self-review is enough" | `review-slice` is a different role than implementer. |
| "We'll need that abstraction later" | Climb `ponytail` first. Speculative code is skipped. |
| "Ponytail review can wait" | `ponytail-review` runs on every slice diff, and on a trivial diff. |
