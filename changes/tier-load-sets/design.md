# Design: tier-scoped skill load sets

## Problem

`implement-slice` always pulls full TDD and often git-worktrees. Agents load ceremony skills on every tier, including trivial and small changes that do not need them.

## Solution

Add a **Load sets** table to `harness/SKILL.md` naming the mandatory skills per tier, and mark heavy skills as load-only-when-required. Point `implement-slice` at that table so worktrees/TDD are not unconditional when the Testing contract or host does not need them.

| Tier | Mandatory load | Optional (only if needed) |
|---|---|---|
| Trivial | `ponytail-review` on the diff | — |
| Small | `harness` → design/ledger → `ponytail` + `implement-slice` → `review-slice` | `test-driven-development` when Testing contract requires a check; `using-git-worktrees` only if creating a worktree |
| Full | Dispatch phases as today | Same optionals inside implement |

## Acceptance criteria

- [x] `harness/SKILL.md` has a Load sets section matching the table above
- [x] `implement-slice` no longer marks TDD/worktrees as unconditionally REQUIRED; ties them to the Testing contract / explicit worktree creation
- [x] Pack tests still pass

## Slice

`tier-load-sets` — skill wording. `pr_policy: one_slice_one_pr`.
