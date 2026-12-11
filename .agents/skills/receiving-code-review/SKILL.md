---
name: receiving-code-review
description: Use when receiving code review feedback, before implementing suggestions, especially if feedback seems unclear or technically questionable - requires technical rigor and verification, not performative agreement or blind implementation
---

# Code Review Reception

Review feedback is a suggestion to evaluate, not an order. Verify before implementing, ask before assuming, and put technical correctness ahead of social comfort.

## Steps

1. **Read** all of the feedback before reacting.
2. **Understand** — restate each item in your own words. If **any** item is unclear, stop and ask about it before implementing anything; items are often related.
3. **Verify** against the codebase: is it correct here, does it break existing behavior, is there a reason for the current code, does it hold across supported platforms/versions, does the reviewer have the full context?
4. **YAGNI check** — for "implement it properly" suggestions, grep for real usage. Unused → propose removing it instead.
5. **Respond** with a technical acknowledgment or reasoned pushback (below).
6. **Implement** one item at a time, in this order: blocking (breakage, security) → simple (typos, imports) → complex (logic, refactors). Test each; check for regressions.

## By source

- **The user:** trusted; implement once understood. Still ask if the scope is unclear.
- **External reviewer:** be skeptical but check carefully. Can't verify? Say "I can't verify this without [X]. Should I investigate, ask, or proceed?" Conflicts with a decision the user already made → discuss with the user first.

## Push back when

The suggestion breaks existing behavior, the reviewer lacks context, the feature is unused, it's wrong for this stack, legacy/compatibility constraints apply, or it conflicts with the user's architecture. Use technical reasoning, specific questions, and references to working code or tests. Involve the user for architectural disagreements.

## How to respond

- Correct feedback: "Fixed. [what changed]" — or just fix it. No "You're absolutely right!", "Great point!", or thanks of any kind.
- Your pushback was wrong: "You were right — I checked [X] and it does [Y]. Implementing now." No long apology.
- GitHub inline comments: reply in the comment thread, not as a top-level PR comment.

**No-person mode:** don't stop to ask about unclear items; pick the reading that fits the code, note it as an assumption, and continue. A conflict with a decision the user already made is a stop condition (`references/no-person-mode.md` under the harness home).

Examples and common mistakes: `references/review-examples.md`.
