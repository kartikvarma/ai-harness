---
name: changes-ledger
description: Use when creating or updating the changes/ ledger after a design is approved, or when a slice or task status changes.
---

# Changes ledger

## Overview

The file ledger is the only work-item store in v1. Do not run this before the design gate.

Schema: `references/changes.schema.md`. Templates: `templates/changes.yml`, `templates/task.md`.

## Create (after design gate)

1. Choose `id`: lowercase slug of the title, unique under `changes/`.
2. Create `changes/<id>/design.md` with the **approved** design. Do not leave it under `docs/superpowers/specs/`.
3. Write `changes/changes.yml` (`status: proposed`, slices empty until `vertical-slice` runs).
4. **Workspace:** write the full yaml at the workspace parent. After slices exist, also write `<member>/changes/changes.yml` containing only slices whose `repo` equals that member. Same `id`. Copy that member’s task markdown into the member repo if the task lives there.
5. **Single project:** one ledger at the repo root. Omit `slices[].repo`.

## Update

On every slice or task status change, rewrite both parent and member yaml so they match. Allowed statuses: `proposed` | `in_progress` | `review` | `done` | `blocked`.

After the slice plan gate, write `changes/<id>/plan.md` and fill `slices` / `pr_policy`.

After each task is defined, add `changes/<id>/tN-<slug>.md` from `templates/task.md` and point `tasks[].path` at it.

## Commit

`changes/` is committed with the change. `workspace.yml` is not.
