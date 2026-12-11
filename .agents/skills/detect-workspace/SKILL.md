---
name: detect-workspace
description: Use when you need to know if cwd is a single git project or a multi-repo workspace, or when workspace.yml is missing or stale.
---

# Detect workspace

## Overview

Classify the tree, write gitignored `workspace.yml` only for workspaces, confirm the map with the user when it is new or membership changed.

Schema: `references/workspace.schema.md`. Template: `templates/workspace.yml`.

## Procedure

1. Start at absolute cwd. Walk up toward filesystem root.

2. At each directory D:
   - If D contains `workspace.yml`, load it. Then go to Refresh.
   - Count immediate child directories that contain a `.git` file or directory (submodules count). If that count is ≥ 2, D is a **workspace**.
   - If D contains `.git` and is not a workspace, D is a **single project**. Stop walking.

3. Prefer an existing `workspace.yml` over rediscovery. If neither workspace nor project is found, ask the user where the root is.

4. **Single project:** do not write `workspace.yml`. Report `{ kind: project, root: D }` and stop.

5. **Workspace — write or refresh** `D/workspace.yml`:
   - `root`: absolute path of D
   - New members: add with `role: unknown`
   - Existing members: keep `role`
   - Missing members: ask before removing
   - Ensure `workspace.yml` is gitignored (`templates/gitignore-workspace`). Never `git add` it.

6. **Confirm** with the user if the file was created, membership changed, or any role is `unknown`. Ask for roles. If the file existed and membership is unchanged, skip the confirm. No-person mode: infer roles instead of asking and list them in the design Assumptions. Never remove a missing member without the user.

7. Report `{ kind: workspace, root, members }`.

Treat a monorepo (`packages/` without nested `.git`) as a **single project**.
