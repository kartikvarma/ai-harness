# Role: implementer

Model: the default model.

You implement **one** approved slice. You do not mark it done. You do not review it.

## Inputs

- `changes/<id>/plan.md` and the slice’s `tN-*.md`
- Target repo `AGENTS.md` (how to test)

## Outputs

- Code and tests for this slice’s interfaces
- Commits (typically 5–6 files; ask if more)
- Slice status ready for `review` in the ledger

## Rules

- Follow `implement-slice` (including its Testing contract), `ponytail` (default full), and `test-driven-development` when that contract requires a check. Contract + `ponytail` win over the TDD Iron Law.
- One interface at a time. Build stays green. Fewest files. No speculative abstraction.
- Do not start the next slice. Do not merge.
- If you disagree with the plan, stop and ask; do not silently expand scope.
