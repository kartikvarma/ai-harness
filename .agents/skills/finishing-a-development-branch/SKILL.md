---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and you need to decide how to integrate the work - guides completion of development work by presenting structured options for merge, PR, or cleanup
---

# Finishing a Development Branch

Verify tests → detect environment → present the menu → run the choice → clean up.

**No-person mode:** verify tests, push the branch, open a PR, and stop. Do not present options, merge, discard, or clean up worktrees (`references/no-person-mode.md` under the harness home).

## Steps

1. **Verify tests.** Run the project's test command. Failing → show the failures, say merge/PR can't proceed until they pass, and stop.

2. **Detect environment.**

   ```bash
   GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
   GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
   ```

   Normal repo (`GIT_DIR == GIT_COMMON`) or worktree on a named branch → 4-option menu. Worktree on detached HEAD → 3-option menu (no merge, no cleanup).

3. **Base branch:** `git merge-base HEAD main || git merge-base HEAD master`, or ask "This branch split from main — is that correct?"

4. **Present exactly this menu, no extra explanation.**

   ```
   Implementation complete. What would you like to do?

   1. Merge back to <base-branch> locally
   2. Push and create a Pull Request
   3. Keep the branch as-is (I'll handle it later)
   4. Discard this work

   Which option?
   ```

   Detached HEAD: options are "Push as new branch and create a Pull Request", "Keep as-is", "Discard this work".

5. **Run the choice.**
   - **Merge:** `cd` to the main repo root (`git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel`), `git checkout <base> && git pull && git merge <branch>`, run tests on the merged result. Only after that succeeds: clean up (step 6), then `git branch -d <branch>`.
   - **PR:** `git push -u origin <branch>`, open a PR with a summary and test plan. Keep the worktree.
   - **Keep:** report "Keeping branch <name>. Worktree preserved at <path>." Keep the worktree.
   - **Discard:** show what will be deleted (branch, commit list, worktree path) and require the user to type `discard`. Only then `cd` to the main root, clean up (step 6), and `git branch -D <branch>`.

6. **Clean up (merge and discard only).** Normal repo → nothing to do. Worktree under `.worktrees/`, `worktrees/`, or `~/.config/superpowers/worktrees/` → from the main root, `git worktree remove "<path>" && git worktree prune`. Any other worktree belongs to the host: leave it (use a workspace-exit tool if the host has one).

## Never

- Proceed or merge with failing tests, or merge without testing the merged result
- Discard without the typed `discard` confirmation
- Force-push without an explicit request
- Remove a worktree before the merge succeeds, from inside it, or when you didn't create it

Quick-reference table, PR template, common mistakes: `references/finishing-reference.md`.
