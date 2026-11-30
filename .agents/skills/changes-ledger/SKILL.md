---
name: changes-ledger
description: Use when creating or updating the changes/ ledger after a design is approved, or when a slice or task status changes.
---

# Changes ledger

## Overview

The file ledger is the only work-item store in v1. Do not run this before the design gate. `scripts/changes.sh` is the only writer of `changes/<id>/change.yml`. Do not hand-edit that file.

Schema: `references/changes.schema.md`. Templates: `templates/change.yml`, `templates/task.md`.

### Resolve the script

`scripts/changes.sh` lives in the pack, not in the project being edited (unless that project is a project install or a checkout of this pack). Resolve `CHANGES_SH` in this order and use the first executable file:

1. `<harness-home>/scripts/changes.sh` — harness home is the absolute path in the host instruction block (user install, typically `~/.ai-harness`) or the directory that contains this pack's `AGENTS.md` (project install).
2. `scripts/changes.sh` under the current workspace parent or project root (a checkout of this pack, or a project install).
3. If neither exists, stop and tell the user to run `./install.sh` or `./install.sh update` from a checkout of this pack.

Always pass `--root` as the workspace parent or the project root — the tree that should contain `changes/` and optional `workspace.yml`. The script finds `workspace.yml` by walking up from `--root` (or cwd when `--root` is omitted) and rewrites member ledgers. Do not pass the harness home as `--root` unless you are editing the harness itself.

Invoke it as `"$CHANGES_SH" --root <workspace-or-project-root> <command> ...`.

## Create (after design gate)

1. Choose `id`: lowercase slug of the title, unique under `changes/`.
2. Create `changes/<id>/design.md` with the **approved** design.
3. Run `"$CHANGES_SH" --root <root> init --id <id> --title "<title>" --kind <feature|bug|new-repo>`.
4. **Small tier:** `"$CHANGES_SH" --root <root> meta --id <id> --pr-policy one_slice_one_pr`, then `"$CHANGES_SH" --root <root> add-slice` for the one slice. Acceptance criteria stay in `design.md`. No `plan.md` and no `tN` file.
5. **Full tier:** leave slices empty until `vertical-slice` runs.
6. **Workspace:** the script writes the full yaml at the workspace parent and a member yaml for each slice `repo`. **Single project:** one ledger. The script omits `slices[].repo`.

## Update

On every slice or task status change, run the script. Allowed statuses: `proposed` | `in_progress` | `review` | `done` | `blocked`.

- `"$CHANGES_SH" --root <root> meta --id <id> --status <status> --pr-policy <policy>`
- `"$CHANGES_SH" --root <root> add-slice --id <id> --slice <slice> [--repo <member>] [--interface <name> ...]`
- `"$CHANGES_SH" --root <root> set-slice --id <id> --slice <slice> --status <status>`
- `"$CHANGES_SH" --root <root> add-task --id <id> --slice <slice> --task <task> --title "<title>" --path <path>`
- `"$CHANGES_SH" --root <root> set-task --id <id> --slice <slice> --task <task> --status <status>`
- `"$CHANGES_SH" --root <root> validate --id <id>`

After the full-tier slice plan gate, write `changes/<id>/plan.md`. The script stores `pr_policy` and the slices.

After each full-tier task is defined, add `changes/<id>/tN-<slug>.md` from `templates/task.md` and pass that path to `add-task`.

## Commit

`changes/` is committed with the change. `workspace.yml` is not.
