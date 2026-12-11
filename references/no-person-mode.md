# No-person mode

Read this only when the user asks for no-person mode. The default is interactive.

## The one confirmation

Before any write (`changes/`, `workspace.yml`, source files, branches, `git init`), you may read the tree to pick a tier. Then send this message and wait for an explicit yes. Nothing else in the run waits for the user unless a stop condition hits.

```
No-person mode — confirm to start.

Change: <one-line problem>
Tier: <trivial|small|full> — <reason>
Repos: <repo list>

Steps that will run:
1. <step> — default: <what replaces the gate>
2. ...

Stops and asks you if: <stop conditions below>
Never: merge, discard, force-push.

Reply "yes" to run, or tell me what to change.
```

List only the steps this tier runs, in order, using the table below. Any reply other than a clear yes keeps you in interactive mode, or revises the plan and asks again.

## Gate defaults

| Gate | Interactive | No-person default |
|---|---|---|
| Tier | Wait for confirmation | Covered by the one confirmation |
| Workspace map (`detect-workspace`) | Confirm new map / `unknown` roles | Infer roles from each repo's README / manifest; leave `unknown` if unclear; list them in the design Assumptions |
| Clarifying questions (`brainstorming`) | Ask up to three | Do not ask. Pick the reading that fits existing code; write each choice in Assumptions |
| Approaches | Propose 2–3, user picks | Pick the recommended one; name the rejected ones in one line each |
| Design approval | Present sections, wait | Write `changes/<id>/design.md` with `Mode: no-person` and an `## Assumptions` list, then continue |
| PR policy (`vertical-slice`) | Ask once | `one_slice_one_pr` |
| Slice plan | Wait for approval | Write `plan.md` and continue |
| Commit over 5–6 files | Ask | Split into smaller commits |
| Worktree | Ask before creating | Do not create one; use a branch |
| Review (`review-slice`) | Wait for the user | Fix open findings, re-review once, record any `wontfix` with a reason in the review notes, then continue |
| Finish (`finishing-a-development-branch`) | User picks merge / PR / keep / discard | Push the branch and open a PR. Do not merge |
| New repo, unknown stack (`new-repo`) | Ask | Stop condition |

## Stop conditions

Stop, report where the run stands, and wait for the user when any of these happens:

- A merge, branch discard, history rewrite, or force-push would be needed
- The work would change an acceptance criterion or add scope beyond the confirmed steps
- Review feedback conflicts with a decision the user already made
- A critical or high security finding is still open after one fix round
- The build or tests cannot be made green after one fix round
- Credentials, secrets, or access are missing
- A new repo has no known stack or test command

Set the ledger slice `status: blocked` before stopping.

## Final report

End with: steps run, PRs opened, the Assumptions list, any `wontfix` findings, and any stop condition hit.
