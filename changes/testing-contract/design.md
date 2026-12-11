# Design: one harness testing contract

## Problem

`test-driven-development` states an absolute Iron Law (no production code without a failing test). `ponytail` and `implement-slice` allow trivial one-liners with no test and forbid inventing a test runner. Models oscillate between the two.

## Solution

1. Publish a single **Testing contract** block in `implement-slice` (source of truth for harness coding).
2. Put the same contract at the top of `test-driven-development/SKILL.md` as a harness override that wins when this pack is loaded; keep the red-green procedure below for cases the contract requires a check.
3. One-line pointer in `ponytail` “Lazy code without its check” section to that contract (no restated essay).

## Testing contract (normative)

1. If the target project names a test command → one failing check per interface the slice owns, then implement until green. Never invent a runner.
2. If there is no test runner → one runnable self-check for non-trivial logic (branch, loop, parser, money/security path).
3. Trivial one-liner / pure docs / config-only → no test.
4. When this contract and the TDD Iron Law disagree, this contract wins under the harness.

## Acceptance criteria

- [x] `implement-slice` contains the four-rule Testing contract as a named section
- [x] `test-driven-development/SKILL.md` opens with the same contract as a harness override (Iron Law does not override it)
- [x] `ponytail` points at the contract instead of restating a conflicting rule at length
- [x] `./tests/changes_test.sh` and `./tests/install_test.sh` still pass

## Slice

`testing-contract` — skill wording only. `pr_policy: one_slice_one_pr`.
