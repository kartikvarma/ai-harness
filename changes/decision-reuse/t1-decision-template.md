# Task: Decision table checker

- **id:** t1
- **slice:** decision-template
- **status:** done
- **repo:** omit

## Acceptance criteria

- [x] `scripts/decisions.sh validate` exits 0 when the task has no Decisions section
- [x] The same command exits 0 for an empty Decisions table
- [x] The same command exits 0 for a closed row whose predecessor is `none` or another row
- [x] The same command exits non-zero for placeholder args, a cycle, an unknown predecessor, a duplicate id, an empty guard, and a slow action
- [x] `templates/task.md` contains an empty Decisions table and validates

## Interfaces this task owns

- `scripts/decisions.sh validate` — accept a closed decision table and reject a bad row

## Test plan

`sh tests/decisions_test.sh` must pass. `sh tests/changes_test.sh` must still pass.

## Decisions

Resolved actions only. Run `scripts/decisions.sh validate` on this file. Leave the table empty until every argument is literal.

| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |

## Notes
