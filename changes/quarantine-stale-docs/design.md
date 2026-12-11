# Design: quarantine stale prompt.md and extras

## Problem

`prompt.md` is outdated design notes (mentions Linear/Jira/GH issues) but `install.sh` still copies it into the pack home. `extras/` is upstream Superpowers material agents may wander into; it is not part of the live skill path.

## Solution

1. Replace `prompt.md` with a short historical stub that points at `README.md` / `AGENTS.md` and says v1 is file-ledger only.
2. Add `extras/README.md` stating extras are not loaded by the harness; do not read unless authoring/vendoring skills.
3. Add matching Do-not lines in `AGENTS.md`.
4. Keep install copying `prompt.md` (now the stub). Do not install `extras/` (already true).

## Acceptance criteria

- [x] `prompt.md` no longer recommends Linear/Jira/GitHub issue APIs
- [x] `extras/README.md` tells agents not to load extras during normal harness work
- [x] `AGENTS.md` Do-not mentions `prompt.md` and `extras/`
- [x] Install/ledger tests still pass

## Slice

`quarantine-stale-docs` — docs only. `pr_policy: one_slice_one_pr`.
