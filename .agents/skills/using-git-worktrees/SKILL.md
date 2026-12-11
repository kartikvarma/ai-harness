---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from current workspace or before executing implementation plans - ensures an isolated workspace exists via native tools or git worktree fallback
---

# Using Git Worktrees

Detect existing isolation first, then use a native worktree tool, then fall back to `git worktree`. Never fight the host's own isolation.

**No-person mode:** do not create a worktree; work on a branch (`references/no-person-mode.md` under the harness home).

## Step 0: Detect existing isolation

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
git rev-parse --show-superproject-working-tree 2>/dev/null   # prints a path → submodule
```

- `GIT_DIR != GIT_COMMON` and not a submodule → already in a linked worktree. Report the path and branch (or "detached HEAD, externally managed; branch needed at finish"). Skip to Step 2. Do not create another.
- Otherwise (normal checkout or submodule): use any worktree preference already stated in your instructions. If none, ask: "Would you like me to set up an isolated worktree? It protects your current branch from changes." Declined → work in place, skip to Step 2.

## Step 1: Create the worktree

**1a. Native tool (preferred).** If you have one (`EnterWorktree`, `WorktreeCreate`, `/worktree`, a `--worktree` flag), use it and skip to Step 2.

**1b. Git fallback** — only with no native tool.

1. Pick the directory, first match wins: a directory named in your instructions → existing `.worktrees/` → existing `worktrees/` → existing `~/.config/superpowers/worktrees/<project>` → default `.worktrees/`.
2. Project-local directory: it **must** be gitignored. Check with `git check-ignore -q <dir>`; if not ignored, add it to `.gitignore` and commit first.
3. Create: `git worktree add "<dir>/<branch>" -b "<branch>" && cd "<dir>/<branch>"`.
4. Permission error (sandbox)? Tell the user and work in the current directory.

## Step 2: Setup and baseline

1. Install dependencies with the project's own commands (see reference for common ones).
2. Run the project's test command. Failing → report the failures and ask whether to proceed. Passing → report:

```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

## Never

- Create a worktree when Step 0 found isolation
- Use `git worktree add` when a native tool exists
- Create a project-local worktree that isn't gitignored
- Proceed on failing baseline tests without asking

Setup commands, quick-reference table, common mistakes: `references/worktrees-reference.md`.
