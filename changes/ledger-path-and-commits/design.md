# Design: per-feature change.yml + commit prefixes

## Problem

The work ledger lives at `changes/changes.yml`, beside feature folders, so it is not scoped to one change. Commit messages have no required conventional prefix.

## Solution

1. **Ledger path:** `scripts/changes.sh` is the only writer of `changes/<id>/change.yml` (inside the feature directory). Workspace member copies are `<member>/changes/<id>/change.yml`. Same YAML shape; each change has its own file.
2. **Template/docs:** Rename `templates/changes.yml` → `templates/change.yml`. Update schema, skills, README, and tests to the new path and filename.
3. **Commits:** Use `feat:` when `kind` is `feature` or `new-repo`; use `chore:` for bug fixes and other maintenance.

## Acceptance criteria

- [ ] `changes.sh init` creates `changes/<id>/change.yml`, not `changes/changes.yml`
- [ ] Workspace member ledgers are written under `<member>/changes/<id>/change.yml`
- [ ] `tests/changes_test.sh` passes against the new paths
- [ ] Schema, skills, README, and template refer to `change.yml` in the feature directory
- [ ] Implement-slice (and related commit guidance) requires `feat:` / `chore:` as above

## Slice

`ledger-path-and-commits` — path move in the script + tests + docs/skills + commit prefix wording. `pr_policy: one_slice_one_pr`.
