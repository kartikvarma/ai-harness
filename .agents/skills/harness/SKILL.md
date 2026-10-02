---
name: harness
description: Use when the user wants a new feature, a bug fix, or a new repository, or says /harness. Also use at the start of work in a multi-repo workspace.
---

# Harness

## Overview

Product loop for features, bugs, and new repos. Gates are blocking. No implementation files, `changes/`, or `git init` before the design gate.

## Dispatch

| Phase | Skill | Gate |
|---|---|---|
| detect | `detect-workspace` | Confirm map if new/changed/`unknown` roles |
| explore | `brainstorming` (use `agents/explorer.md`) | Problem framing |
| design | continue `brainstorming` (use `agents/designer.md`) | Architecture — **first files allowed after this** |
| ledger | `changes-ledger` | — |
| slices | `vertical-slice` | Slice list + `pr_policy` |
| each slice | `implement-slice` (with `ponytail`) then `review-slice` (with `ponytail-review`) | Review accepted |
| new repo | `new-repo` after design gate, then ledger → slices | — |
| finish | `finishing-a-development-branch` | User picks merge/PR/keep |

Bugs: if behavior is unexpected, run `systematic-debugging` during explore.

## Path override

Superpowers skills default to `docs/superpowers/`. Do not use those paths. After the design gate, write `changes/<id>/design.md` and `changes/<id>/plan.md` only.

Pack-relative paths (`agents/`, `references/`, `templates/`) resolve from the harness home. In a project install, that home is the directory that contains `AGENTS.md`. In a user install, it is the absolute path in the host instruction block. Do not look for those directories in the project being edited unless that project is the harness home.

## Subagents

If the host can spawn children, inject the matching file from `agents/` into the child prompt. Children cannot spawn children — keep orchestration in this session. If the host cannot spawn, play the role yourself.

## Red flags

| Excuse | Reality |
|---|---|
| "It's a small fix" | Still detect → explore → design gate. The design can be short. |
| "I'll add changes.yml later" | Ledger is created at the design gate, not at the end. |
| "OWASP doesn't apply" | Run the checklist; skip items with a one-line reason. |
| "I'll batch commits, it's faster" | 5–6 files or ask. `pr_policy` was already chosen. |
| "Self-review is enough" | `review-slice` is a different role than implementer. |
| "We'll need that abstraction later" | Climb `ponytail` first. Speculative code is skipped. |
| "Ponytail review can wait" | `ponytail-review` is a required pass on every slice diff. |
