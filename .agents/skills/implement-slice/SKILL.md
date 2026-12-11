---
name: implement-slice
description: Use when implementing one approved vertical slice — interfaces, tests, and code that must not break the build.
---

# Implement slice

## Overview

One approved slice. Climb the ladder, then the smallest check, then the code. Keep the build green.

**REQUIRED SUB-SKILL:** `ponytail` (default **full**). Read the slice and the code it touches, then stop at the first rung that holds. `ponytail` decides how much code exists.
**OPTIONAL SUB-SKILL:** `test-driven-development` — load only when the Testing contract requires a check (red-green order). When TDD disagrees with this contract or with `ponytail` on how much to write, this contract and `ponytail` win.
**OPTIONAL SUB-SKILL:** `using-git-worktrees` — load only when creating an isolated worktree (ask first). Do not load it “just in case.”
Implement in this session using the `agents/implementer.md` role. If the host can spawn, one child may implement. Inject `ponytail` into that child. That child does not review. See `harness` Load sets for the tier’s mandatory list.

## Testing contract

Normative for harness coding. Wins over the TDD Iron Law when they conflict.

1. Target project names a test command → one failing check per interface this slice owns, then implement until green. Never invent a runner.
2. No test runner → one runnable self-check for non-trivial logic (branch, loop, parser, money/security path).
3. Trivial one-liner, pure docs, or config-only → no test.
4. No extra fixtures, factories, or per-function suites unless the project already uses them for that kind of change.

## Procedure

1. Read the spec and the **target repo’s** `AGENTS.md` for test/build commands. Never invent a test runner. On the full tier the spec is `changes/<id>/plan.md` and the slice’s task files. On the small tier the spec is `changes/<id>/design.md`.

2. For each interface the slice owns:
   - Write the contract `ponytail` still allows (types, signatures, HTTP schema, or module API). Skip a speculative interface and say so in one line.
   - **Checks:** follow the Testing contract above.
   - Do not start the next interface until this one is green.

3. **Build:** after each interface, run the project’s test/build command. If it fails, fix before continuing. Do not leave the main flow broken.

4. **Commits:** typically 5–6 files. If a commit would be larger, **ask**. Prefix: `feat:` when the change `kind` is `feature` or `new-repo`; `chore:` for bug fixes and other maintenance. Rest of the message says what the interface/slice did.

5. **PRs:** follow `pr_policy` from `change.yml`. Do not merge unless the user asks.

   No-person mode: split oversized commits instead of asking, and use a branch instead of a worktree (`references/no-person-mode.md`).

6. Call `changes-ledger` to set the slice `status: review` and mark finished tasks `done`.
