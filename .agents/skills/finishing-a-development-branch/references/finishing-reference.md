# Finishing reference

Read when a step in `SKILL.md` is unclear.

## Quick reference

| Option | Merge | Push | Keep worktree | Delete branch |
|---|---|---|---|---|
| 1. Merge locally | yes | — | — | yes |
| 2. Create PR | — | yes | yes | — |
| 3. Keep as-is | — | — | yes | — |
| 4. Discard | — | — | — | yes (force) |

## PR body template

```bash
gh pr create --title "<title>" --body "$(cat <<'EOF'
## Summary
<2-3 bullets of what changed>

## Test Plan
- [ ] <verification steps>
EOF
)"
```

Use the host's own PR tool instead of `gh` when it provides one.

## Common mistakes

- **Skipping tests:** merges broken code or opens a failing PR.
- **Open-ended question:** "What next?" is ambiguous; present the fixed menu.
- **Removing the worktree for option 2:** the user needs it to address PR feedback.
- **Deleting the branch before removing the worktree:** `git branch -d` fails while a worktree references it.
- **Running `git worktree remove` from inside the worktree:** fails; `cd` to the main root first.
- **Removing a host-owned worktree:** causes phantom state; only remove worktrees under `.worktrees/`, `worktrees/`, or `~/.config/superpowers/worktrees/`.
- **Discard without typed confirmation:** loses work.
