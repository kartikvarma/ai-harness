# Task: Host routes for a stored decision

- **id:** t2
- **slice:** reuse-rules
- **status:** proposed
- **repo:** omit

## Acceptance criteria

- [ ] `implement-slice` says to run a stored test command and not reload that skill to choose it
- [ ] `implement-slice` says a non-zero exit returns to the actor
- [ ] `review-slice` says the four passes stay a slow call
- [ ] `harness` says the design gate and the `pr_policy` question are not rows
- [ ] `agents/implementer.md` says not to reload a skill named in `bypass` when the row is eligible
- [ ] `README.md` says a resolved Decisions row runs from its guard

## Interfaces this task owns

- Host routes `reuse`, `return`, and `abstain` as sentences in the skills named above

## Test plan

`sh tests/decisions_test.sh` must pass, including the gate sentences. `sh tests/install_test.sh` must pass.

## Decisions

Resolved actions only. Run `scripts/decisions.sh validate` on this file. Leave the table empty until every argument is literal.

| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |

## Notes
