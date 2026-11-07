#!/bin/sh
# Validate a task file Decisions table. A missing section is valid.
set -eu
exec python3 - "$@" <<'PY'
import sys
from pathlib import Path

SLOW = {
    "design-gate",
    "pr-policy",
    "review-slice",
    "owasp-web",
    "owasp-api",
    "ponytail-review",
}
HEADER = ["id", "action", "args", "predecessor", "guard", "bypass"]


def die(message):
    print("decisions.sh: " + message, file=sys.stderr)
    sys.exit(1)


def cells(line):
    return [part.strip() for part in line.strip().strip("|").split("|")]


def is_rule(cols):
    return bool(cols) and all(col and set(col) <= set("-:") for col in cols)


def load_rows(text):
    lines = text.splitlines()
    start = None
    for index, line in enumerate(lines):
        if line.strip() == "## Decisions":
            start = index + 1
            break
    if start is None:
        return None
    header = None
    rows = []
    for line in lines[start:]:
        stripped = line.strip()
        if stripped.startswith("#"):
            break
        if header is None:
            if not stripped or not stripped.startswith("|"):
                continue
            header = cells(line)
            if header != HEADER:
                die("Decisions header must be: " + " | ".join(HEADER))
            continue
        if not stripped:
            break
        if not stripped.startswith("|"):
            die("Decisions table ended early: " + stripped)
        cols = cells(line)
        if is_rule(cols):
            continue
        if len(cols) != 6:
            die("a decision row needs 6 cells")
        rows.append(cols)
    if header is None:
        die("Decisions section has no table")
    return rows


def validate(rows):
    by_id = {}
    for ident, action, args, pred, guard, bypass in rows:
        if not ident or ident in by_id:
            die("duplicate or empty id: " + ident)
        if not action or not args or not guard or not bypass:
            die(ident + " has an empty field")
        if action in SLOW:
            die(ident + " stores a slow action: " + action)
        if "<" in args or "{" in args or "TODO" in args:
            die(ident + " has unresolved args")
        by_id[ident] = pred
    for ident, pred in by_id.items():
        if pred != "none" and pred not in by_id:
            die(ident + " has an unknown predecessor: " + pred)
    visiting = set()

    def walk(ident):
        if ident in visiting:
            die("decision cycle at " + ident)
        visiting.add(ident)
        pred = by_id[ident]
        if pred != "none":
            walk(pred)
        visiting.remove(ident)

    for ident in by_id:
        walk(ident)


def main():
    if len(sys.argv) != 3 or sys.argv[1] != "validate":
        die("usage: decisions.sh validate <task.md>")
    path = Path(sys.argv[2])
    if not path.is_file():
        die("no such file: " + str(path))
    rows = load_rows(path.read_text())
    if rows is None:
        return
    validate(rows)


if __name__ == "__main__":
    main()
PY
