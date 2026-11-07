# Decision reuse

Approved design for branch `harnessmm`. `pr_policy: batched`.

A task file may hold a `Decisions` table. Each row is an action whose arguments are already literal. `scripts/decisions.sh validate` accepts a closed table and rejects a bad row. Old tasks with no `Decisions` section stay valid.

The host runs a row when the predecessor has run (or is `none`), the latest tool receipt makes the guard true, and `args` is the command. The host does not reload the skill named in `bypass`. A failed receipt, a missing receipt, or a new judgment returns to the actor.

These actions are never rows: `design-gate`, `pr-policy`, `review-slice`, `owasp-web`, `owasp-api`, `ponytail-review`. The design gate, the `pr_policy` question, and the four review passes stay slow calls.

`changes.yml` stores status only. There is no token ledger, no certificate file, and no script that rewrites skills.
