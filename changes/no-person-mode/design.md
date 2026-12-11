# Design: no-person mode

## Problem

Harness gates say "wait for the user" (tier, workspace map, design, PR policy, slice plan, review, finish). Background and cloud agents either stall on those gates or invent approval.

## Solution

1. Two modes: `interactive` (default) and `no-person`. No-person runs only when the user asks for it.
2. **One upfront confirmation.** Before any harness write, the agent may look around read-only to pick a tier, then sends one message: tier, every step that will run, the default used at each gate, and the stop conditions. Nothing is written until the user says yes. That reply is the only approval in the run.
3. The full spec (confirmation template, gate → default table, stop conditions) lives in `references/no-person-mode.md`, read only when the mode is requested. `harness` has a short Modes section that points there.
4. Each gated skill gets a one-line override pointing at that reference.
5. Stop conditions always return to the user: merge, discard or other destructive git, scope change that alters acceptance criteria, unresolved critical/high security finding, a build that cannot be made green, missing credentials.
6. The design file records `Mode: no-person` and an Assumptions list in place of the design approval.

## Acceptance criteria

- [x] `references/no-person-mode.md` has the confirmation template listing tier, steps, gate defaults, and stop conditions
- [x] `harness` says no-person needs one explicit confirmation before any write, and defaults to interactive
- [x] Every gate (tier, detect-workspace confirm, brainstorming questions/approval, PR policy, slice plan, commit-size ask, worktree ask, review wait, finish choice, new-repo unknown stack) has a no-person default
- [x] No-person never merges, discards, or force-pushes
- [x] `AGENTS.md` routes a no-person request to `harness`
- [x] Pack tests pass

## Slice

`no-person-mode` — docs/skills only. `pr_policy: one_slice_one_pr`.
