# Verification patterns

Read when unsure whether a check counts as evidence.

## Patterns

| Claim | Good | Bad |
|---|---|---|
| Tests pass | Run the command, see `34/34 pass`, then say so | "Should pass now" / "Looks correct" |
| Regression test works | Write → run (pass) → revert the fix → run (**must fail**) → restore → run (pass) | "I've written a regression test" with no red-green check |
| Build passes | Run the build, see exit 0 | "Linter passed" (a linter doesn't compile) |
| Requirements met | Re-read the plan → checklist → check each item → report gaps | "Tests pass, phase complete" |
| Delegated work done | Agent reports success → check the diff → verify → report actual state | Trust the agent's report |

## Red flags

- "should", "probably", "seems to"
- Satisfaction before evidence ("Great!", "Perfect!", "Done!")
- About to commit, push, or open a PR without running checks
- Trusting an agent's success report
- Partial verification
- "Just this once"

## Rationalizations

| Excuse | Reality |
|---|---|
| "Should work now" | Run the check |
| "I'm confident" | Confidence is not evidence |
| "Linter passed" | Linter is not the compiler |
| "Agent said success" | Verify independently |
| "Partial check is enough" | Partial proves nothing |
| "Different wording, rule doesn't apply" | It applies to paraphrases too |

## Why

False completion claims break trust, ship crashes and missing requirements, and cost a redirect plus rework.
