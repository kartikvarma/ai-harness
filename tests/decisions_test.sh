#!/bin/sh
# Decision table: missing section, empty table, closed row, and bad rows.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
SH=$ROOT/scripts/decisions.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

assert() {
  if ! eval "$1"; then
    echo "FAIL: $2" >&2
    echo "  $1" >&2
    exit 1
  fi
  echo "ok: $2"
}

assert_ok() {
  if ! "$SH" validate "$1" >/dev/null; then
    echo "FAIL: $2" >&2
    exit 1
  fi
  echo "ok: $2"
}

assert_bad() {
  if "$SH" validate "$1" >/dev/null 2>&1; then
    echo "FAIL: $2" >&2
    exit 1
  fi
  echo "ok: $2"
}

write_task() {
  # $1 path, $2 body after the Decisions heading. Empty means no heading.
  if [ "$2" = "ABSENT" ]; then
    printf '# Task\n\n## Notes\n' > "$1"
    return
  fi
  cat > "$1" <<EOF
# Task

## Decisions

$2
EOF
}

write_task "$TMP/absent.md" ABSENT
assert_ok "$TMP/absent.md" "missing section is valid"

write_task "$TMP/empty.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |'
assert_ok "$TMP/empty.md" "empty table is valid"

write_task "$TMP/closed.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| write-check | write-check | touch test_x.py | none | interface name is in the task | implement-slice |
| run-test | run-test | pytest -q | write-check | check file exists | implement-slice |'
assert_ok "$TMP/closed.md" "closed rows are valid"

write_task "$TMP/angle.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| run-test | run-test | <command> | none | check file exists | implement-slice |'
assert_bad "$TMP/angle.md" "angle-bracket args are rejected"

write_task "$TMP/brace.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| run-test | run-test | {cmd} | none | check file exists | implement-slice |'
assert_bad "$TMP/brace.md" "brace args are rejected"

write_task "$TMP/todo.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| run-test | run-test | TODO | none | check file exists | implement-slice |'
assert_bad "$TMP/todo.md" "TODO args are rejected"

write_task "$TMP/cycle.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| a | run-a | pytest -q | b | check file exists | implement-slice |
| b | run-b | pytest -q | a | check file exists | implement-slice |'
assert_bad "$TMP/cycle.md" "a cycle is rejected"

write_task "$TMP/missing-pred.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| run-test | run-test | pytest -q | write-check | check file exists | implement-slice |'
assert_bad "$TMP/missing-pred.md" "an unknown predecessor is rejected"

write_task "$TMP/dup.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| run-test | run-test | pytest -q | none | check file exists | implement-slice |
| run-test | run-test | pytest -q | none | check file exists | implement-slice |'
assert_bad "$TMP/dup.md" "a duplicate id is rejected"

write_task "$TMP/guard.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| run-test | run-test | pytest -q | none |  | implement-slice |'
assert_bad "$TMP/guard.md" "an empty guard is rejected"

write_task "$TMP/slow.md" '| id | action | args | predecessor | guard | bypass |
| --- | --- | --- | --- | --- | --- |
| review | review-slice | read the diff | none | diff exists | review-slice |'
assert_bad "$TMP/slow.md" "a slow action is rejected"

assert_ok "$ROOT/templates/task.md" "the task template validates"
assert 'grep -q "not fields of changes.yml" "$ROOT/references/changes.schema.md"' "schema keeps decisions out of changes.yml"
assert 'grep -q "The design gate and the pr_policy question are not rows." "$ROOT/.agents/skills/harness/SKILL.md"' "design gate stays a slow call"
assert 'grep -q "Do not reload this skill to choose it." "$ROOT/.agents/skills/implement-slice/SKILL.md"' "implement-slice reuses a stored command"
assert 'grep -q "A non-zero exit returns to this procedure." "$ROOT/.agents/skills/implement-slice/SKILL.md"' "a failed test returns to the actor"
assert 'grep -q "The four passes stay a slow call." "$ROOT/.agents/skills/review-slice/SKILL.md"' "review-slice stays a slow call"
assert 'grep -q "Do not reload a skill named in bypass when the row is eligible." "$ROOT/agents/implementer.md"' "implementer skips a bypassed skill"
assert 'grep -q "A resolved Decisions row runs when its guard matches the latest receipt." "$ROOT/README.md"' "the loop names guarded reuse"

echo "all decision checks passed"
