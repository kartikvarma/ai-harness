---
name: implement-slice
description: Use when implementing one approved vertical slice — interfaces, tests, and code that must not break the build.
---

# Implement slice

## Overview

One approved slice. Interface first. Tests first. Keep the build green.

**REQUIRED SUB-SKILL:** `test-driven-development`.  
If the host supports isolated worktrees, **REQUIRED SUB-SKILL:** `using-git-worktrees` (ask before creating).  
If the slice has independent tasks and the host can spawn subagents, prefer `subagent-driven-development`; otherwise implement in this session using the `agents/implementer.md` role.

## Procedure

1. Read `changes/<id>/plan.md`, the slice’s task files, and the **target repo’s** `AGENTS.md` for test/build commands. Never invent a test runner.

2. For each interface the slice owns:
   - Write the contract (types, signatures, HTTP schema, or module API)
   - Write tests against that contract
   - Watch them fail
   - Implement until they pass
   - Do not start the next interface until this one is green

3. **Build:** after each interface, run the project’s test/build command. If it fails, fix before continuing. Do not leave the main flow broken.

4. **Commits:** typically 5–6 files. If a commit would be larger, **ask**. Message says what the interface/slice did.

5. **PRs:** follow `pr_policy` from `changes.yml`. Do not merge unless the user asks.

6. Call `changes-ledger` to set the slice `status: review` and mark finished tasks `done`.
