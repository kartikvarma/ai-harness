---
name: changes-ledger
description: Use when creating or updating the changes/ ledger after a design is approved, or when a slice or task status changes.
---

# Changes ledger

## Overview

The file ledger is the only work-item store in v1. Do not run this before the design gate. `scripts/changes.sh` is the only writer of `changes/<id>/change.yml`. Do not hand-edit that file.

Schema: `references/changes.schema.md`. Templates: `templates/change.yml`, `templates/task.md`.

Run the script from the workspace parent or the project root. It finds `workspace.yml` by walking up, and it rewrites member ledgers.

## Create (after design gate)

1. Choose `id`: lowercase slug of the title, unique under `changes/`.
2. Create `changes/<id>/design.md` with the **approved** design.
3. Run `scripts/changes.sh init --id <id> --title "<title>" --kind <feature|bug|new-repo>`.
4. **Small tier:** `scripts/changes.sh meta --id <id> --pr-policy one_slice_one_pr`, then `scripts/changes.sh add-slice` for the one slice. Acceptance criteria stay in `design.md`. No `plan.md` and no `tN` file.
5. **Full tier:** leave slices empty until `vertical-slice` runs.
6. **Workspace:** the script writes the full yaml at the workspace parent and a member yaml for each slice `repo`. **Single project:** one ledger. The script omits `slices[].repo`.

## Update

On every slice or task status change, run the script. Allowed statuses: `proposed` | `in_progress` | `review` | `done` | `blocked`.

- `scripts/changes.sh meta --id <id> --status <status> --pr-policy <policy>`
- `scripts/changes.sh add-slice --id <id> --slice <slice> [--repo <member>] [--interface <name> ...]`
- `scripts/changes.sh set-slice --id <id> --slice <slice> --status <status>`
- `scripts/changes.sh add-task --id <id> --slice <slice> --task <task> --title "<title>" --path <path>`
- `scripts/changes.sh set-task --id <id> --slice <slice> --task <task> --status <status>`
- `scripts/changes.sh validate --id <id>`

After the full-tier slice plan gate, write `changes/<id>/plan.md`. The script stores `pr_policy` and the slices.

After each full-tier task is defined, add `changes/<id>/tN-<slug>.md` from `templates/task.md` and pass that path to `add-task`.

## Commit

`changes/` is committed with the change. `workspace.yml` is not.
