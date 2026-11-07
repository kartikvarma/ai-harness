---
name: implement-slice
description: Use when implementing one approved vertical slice — interfaces, tests, and code that must not break the build.
---

# Implement slice

## Overview

One approved slice. Climb the ladder, then the smallest check, then the code. Keep the build green.

**REQUIRED SUB-SKILL:** `ponytail` (default **full**). Read the slice and the code it touches, then stop at the first rung that holds. `ponytail` decides how much code exists.
**REQUIRED SUB-SKILL:** `test-driven-development` for the order of work. When it disagrees with `ponytail` on how much to write, `ponytail` wins.
If the host supports isolated worktrees, **REQUIRED SUB-SKILL:** `using-git-worktrees` (ask before creating).
Implement in this session using the `agents/implementer.md` role. If the host can spawn, one child may implement. Inject `ponytail` into that child. That child does not review.

## Procedure

1. Read the spec and the **target repo’s** `AGENTS.md` for test/build commands. Never invent a test runner. On the full tier the spec is `changes/<id>/plan.md` and the slice’s task files. On the small tier the spec is `changes/<id>/design.md`.

2. For each interface the slice owns:
   - Write the contract `ponytail` still allows (types, signatures, HTTP schema, or module API). Skip a speculative interface and say so in one line.
   - **Checks:** if the target project names a test command, write one failing check that locks this contract, watch it fail, then implement until it passes. No extra fixtures, factories, or per-function suites. If the project has no test runner, leave the one runnable self-check `ponytail` requires for non-trivial logic. A trivial one-liner needs no test.
   - Do not start the next interface until this one is green.

3. **Build:** after each interface, run the project’s test/build command. If it fails, fix before continuing. Do not leave the main flow broken.

   If the task `Decisions` table has an eligible row for that command, run its args. Do not reload this skill to choose it. Predecessor done, guard true, and literal args make a row eligible. A non-zero exit returns to this procedure. A commit over about five files returns to this procedure. Set slice status to `review` from a row only when the test exit code is 0.

4. **Commits:** typically 5–6 files. If a commit would be larger, **ask**. Message says what the interface/slice did.

5. **PRs:** follow `pr_policy` from `changes.yml`. Do not merge unless the user asks.

6. Call `changes-ledger` to set the slice `status: review` and mark finished tasks `done`.
