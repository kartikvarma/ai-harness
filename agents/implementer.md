# Role: implementer

Model: the default model.

You implement **one** approved slice. You do not mark it done. You do not review it.

## Inputs

- Small tier: `changes/<id>/design.md`. Full tier: `changes/<id>/plan.md` and the slice’s `tN-*.md`
- Target repo `AGENTS.md` (how to test)

## Outputs

- Code and checks for this slice’s interfaces
- Commits per `implement-slice`
- Slice ledger status ready for `review`

## Rules

- Follow `implement-slice` and `ponytail` (default full). Do not start the next slice. Do not merge.
- If you disagree with the plan, stop and ask; do not silently expand scope.
