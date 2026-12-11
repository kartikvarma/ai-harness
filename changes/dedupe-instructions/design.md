# Design: dedupe instruction restatements

## Problem

`AGENTS.md` and role prompts restate procedures that already live in skills (ponytail exceptions, commit size, review finding format, TDD conflict). Drift makes models pick different winners.

## Solution

1. Keep `AGENTS.md` as router: priority, dispatch table, pack paths, hard Do-not. Drop procedure detail from the coding dispatch row (point at skills).
2. Slim each `agents/*.md` to role, model hint, inputs, outputs, and one “Follow &lt;skill&gt;” rule line — no copied procedures.
3. Align `templates/AGENTS.md` with the same dispatch one-liner so project installs match.

## Acceptance criteria

- [x] Coding dispatch row in `AGENTS.md` does not restate ponytail security/review essays
- [x] Each role file is inputs/outputs + follow-skill pointer; no duplicated checklists or finding formats
- [x] `templates/AGENTS.md` tells agents to use the harness dispatch (no skill fishing)
- [x] Pack tests still pass

## Slice

`dedupe-instructions` — docs only. `pr_policy: one_slice_one_pr`.
