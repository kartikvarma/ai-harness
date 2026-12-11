---
name: new-repo
description: Use when starting a brand-new repository after the design for that repo is approved.
---

# New repo

## Overview

Greenfield only **after** the design gate. Then the same ledger and slice loop as an existing project.

## Procedure

1. Confirm the design is approved. If not, return to `harness` explore/design. Create nothing.

2. `git init` at the agreed path. Add a minimal `AGENTS.md` with how to build and test (unknown stack: ask). Merge `templates/AGENTS.md` so later sessions load this pack.

3. Baseline: gitignore, LICENSE if the user wants one, README stub, and the empty test command they named. Make an initial commit only if the user wants one.

4. `kind: new-repo`. Call `changes-ledger`, then `vertical-slice`, then implement/review as `harness` specifies.

5. If this repo sits in a workspace, refresh `workspace.yml` via `detect-workspace` (new member).

No-person mode: an unknown stack or test command is a stop condition. Skip LICENSE unless the confirmed steps named one (`references/no-person-mode.md`).
