# Decision reuse plan

`pr_policy: batched`. Two commits on `harnessmm`. One repo.

## decision-template

Interface: `scripts/decisions.sh validate <task.md>`.

- Empty table and a missing section exit 0.
- A closed row exits 0.
- Placeholder args, a cycle, an unknown predecessor, and a slow action exit non-zero.

Depends on nothing.

## reuse-rules

Interface: three host routes in the skills.

- Reuse a literal row. Do not reload `bypass`.
- Return when the exit code is not 0, the receipt is missing, or the commit would exceed about five files.
- Abstain on the design gate, `pr_policy`, and `review-slice`.

Depends on `decision-template`.
