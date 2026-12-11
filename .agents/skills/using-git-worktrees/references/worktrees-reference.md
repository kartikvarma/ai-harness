# Worktrees reference

Read when a step in `SKILL.md` is unclear.

## Project setup commands

```bash
[ -f package.json ] && npm install
[ -f Cargo.toml ] && cargo build
[ -f requirements.txt ] && pip install -r requirements.txt
[ -f pyproject.toml ] && poetry install
[ -f go.mod ] && go mod download
```

Prefer the commands in the project's own `AGENTS.md` / README when they exist.

## Quick reference

| Situation | Action |
|---|---|
| Already in a linked worktree | Skip creation |
| In a submodule | Treat as a normal repo |
| Native worktree tool available | Use it |
| No native tool | `git worktree add` fallback |
| `.worktrees/` and `worktrees/` both exist | Use `.worktrees/` |
| Neither exists | Instruction file, then legacy global path, then `.worktrees/` |
| Directory not ignored | Add to `.gitignore` and commit first |
| Permission error on create | Work in place and say so |
| Baseline tests fail | Report and ask |

## Common mistakes

- **Fighting the host:** `git worktree add` when the platform already isolates you or has a native tool. The native tool tracks state that raw git hides from it.
- **Nested worktree:** creating one inside an existing worktree because detection was skipped.
- **Tracked worktree contents:** creating a project-local worktree that isn't gitignored.
- **Starting on red:** failing baseline tests make new bugs indistinguishable from old ones.
