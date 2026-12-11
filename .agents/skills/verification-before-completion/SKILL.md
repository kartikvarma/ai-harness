---
name: verification-before-completion
description: Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verification commands and confirming output before making any success claims; evidence before assertions always
---

# Verification Before Completion

## The Iron Law

```
NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE
```

If you haven't run the check in this message, you can't claim it passes.

## Gate

Before any claim of success, completion, or correctness — including paraphrases and implied success:

1. **Identify** the command that proves the claim.
2. **Run** the full command, fresh.
3. **Read** the whole output: exit code, failure count.
4. **Compare** — does the output confirm the claim? If not, report the actual status with the evidence. If so, state the claim with the evidence.

## What counts as evidence

| Claim | Requires | Not enough |
|---|---|---|
| Tests pass | Test output with 0 failures | An earlier run, "should pass" |
| Linter clean | Linter output with 0 errors | A partial check |
| Build succeeds | Build command exit 0 | Linter passing, logs looking fine |
| Bug fixed | Original symptom now passes | Code changed, assumed fixed |
| Regression test works | Red-green verified (fails with the fix reverted) | Passing once |
| Agent finished | The diff shows the changes | The agent's report |
| Requirements met | Line-by-line check against the plan | Tests passing |

## When

Before every commit, PR, task completion, move to the next task, or hand-off to another agent, and before any message saying the work is done or working.

Patterns, red flags, rationalizations: `references/verification-patterns.md`.
