# Receiving review: examples

Read when unsure how to phrase a response.

## Performative vs technical

Reviewer: "Remove legacy code"

- Bad: "You're absolutely right! Let me remove that..."
- Good: "Checking... build target is 10.15+, this API needs 13+. Legacy code is needed for backward compat. The current impl has the wrong bundle ID — fix it, or drop pre-13 support?"

## YAGNI

Reviewer: "Implement proper metrics tracking with database, date filters, CSV export"

- Good: "Grepped the codebase — nothing calls this endpoint. Remove it (YAGNI)? Or is there usage I'm missing?"

## Unclear items

User: "Fix items 1–6." You understand 1, 2, 3, 6.

- Bad: implement 1, 2, 3, 6 now and ask about 4, 5 later.
- Good: "I understand 1, 2, 3, 6. Need clarification on 4 and 5 before implementing."

## Acknowledging correct feedback

- Good: "Fixed. [what changed]" / "Good catch — [issue]. Fixed in [location]." / just fix it.
- Bad: "You're absolutely right!", "Great point!", "Thanks for catching that!", any thanks.

## Correcting your own pushback

- Good: "You were right — I checked [X] and it does [Y]. Implementing now."
- Bad: a long apology, defending the pushback, over-explaining.

## Common mistakes

| Mistake | Fix |
|---|---|
| Performative agreement | State the requirement or just act |
| Blind implementation | Verify against the codebase first |
| Batch without testing | One item at a time, test each |
| Assuming the reviewer is right | Check whether it breaks things |
| Avoiding pushback | Technical correctness over comfort |
| Partial implementation | Clarify all items first |
| Can't verify, proceed anyway | State the limitation, ask for direction |
