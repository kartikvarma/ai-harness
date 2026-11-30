#!/bin/sh
# The only writer of changes/<id>/change.yml. Canonical files start with "# changes.sh".
set -eu
exec python3 - "$@" <<'PY'
import argparse
import sys
from pathlib import Path

MARKER = "# changes.sh"
STATUSES = {"proposed", "in_progress", "review", "done", "blocked"}
KINDS = {"feature", "bug", "new-repo"}
POLICIES = {"one_slice_one_pr", "batched"}


def die(message):
    print("changes.sh: " + message, file=sys.stderr)
    sys.exit(1)


def quote(value):
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    return '"' + escaped + '"'


def unquote(value):
    value = value.strip()
    if len(value) >= 2 and value[0] == '"' and value[-1] == '"':
        return value[1:-1].replace('\\"', '"').replace("\\\\", "\\")
    return value


def split_key(line):
    stripped = line.strip()
    if stripped.endswith(":") and ": " not in stripped:
        return stripped[:-1], None
    if ": " not in line:
        die("bad line: " + line)
    key, value = line.split(": ", 1)
    return key.strip(), value.strip()


def parse_list(value):
    if value == "[]":
        return []
    if not (value.startswith("[") and value.endswith("]")):
        die("bad list: " + value)
    inner = value[1:-1].strip()
    if not inner:
        return []
    return [part.strip() for part in inner.split(",")]


def blank():
    return {
        "version": "1",
        "id": "",
        "title": "",
        "kind": "",
        "status": "",
        "pr_policy": "",
        "slices": [],
    }


def parse(text, label):
    lines = [line for line in text.splitlines() if line.strip()]
    if not lines or lines[0] != MARKER:
        die(label + " was not written by changes.sh")
    led = blank()
    current = None
    task = None
    for line in lines[1:]:
        if line.startswith("      - id: "):
            if current is None:
                die(label + " has a task outside a slice")
            task = {"id": line.split(": ", 1)[1], "title": "", "status": "", "path": ""}
            current["tasks"].append(task)
        elif line.startswith("        "):
            key, value = split_key(line)
            if task is None:
                die(label + " has a field outside a task")
            task[key] = unquote(value) if key == "title" else value
        elif line.startswith("  - id: "):
            current = {
                "id": line.split(": ", 1)[1],
                "status": "",
                "interfaces": [],
                "tasks": [],
            }
            led["slices"].append(current)
            task = None
        elif line.startswith("    "):
            if current is None:
                die(label + " has a field outside a slice")
            key, value = split_key(line)
            if value is None:
                continue
            if key == "interfaces":
                current["interfaces"] = parse_list(value)
            elif key == "tasks":
                if value != "[]":
                    die(label + " has a bad tasks line")
            elif key == "repo":
                current["repo"] = value
            elif key == "status":
                current["status"] = value
            else:
                die(label + " has an unknown slice field: " + key)
        else:
            key, value = split_key(line)
            if value is None:
                continue
            if key == "slices":
                if value != "[]":
                    die(label + " has a bad slices line")
            elif key == "title":
                led["title"] = unquote(value)
            elif key in led:
                led[key] = value
            else:
                die(label + " has an unknown field: " + key)
    return led


def dump(led):
    lines = [
        MARKER,
        "version: 1",
        "id: " + led["id"],
        "title: " + quote(led["title"]),
        "kind: " + led["kind"],
        "status: " + led["status"],
    ]
    if led["pr_policy"]:
        lines.append("pr_policy: " + led["pr_policy"])
    if not led["slices"]:
        lines.append("slices: []")
        return "\n".join(lines) + "\n"
    lines.append("slices:")
    for sl in led["slices"]:
        lines.append("  - id: " + sl["id"])
        if sl.get("repo"):
            lines.append("    repo: " + sl["repo"])
        lines.append("    status: " + sl["status"])
        if sl["interfaces"]:
            lines.append("    interfaces: [" + ", ".join(sl["interfaces"]) + "]")
        else:
            lines.append("    interfaces: []")
        if sl["tasks"]:
            lines.append("    tasks:")
            for task in sl["tasks"]:
                lines.append("      - id: " + task["id"])
                lines.append("        title: " + quote(task["title"]))
                lines.append("        status: " + task["status"])
                lines.append("        path: " + task["path"])
        else:
            lines.append("    tasks: []")
    return "\n".join(lines) + "\n"


def find_root(start):
    current = Path(start).resolve()
    git_root = None
    for candidate in [current, *current.parents]:
        if (candidate / "workspace.yml").exists():
            return candidate
        if git_root is None and (candidate / ".git").exists():
            git_root = candidate
    return git_root or current


def members_of(root):
    path = root / "workspace.yml"
    if not path.exists():
        return None
    found = []
    for line in path.read_text().splitlines():
        stripped = line.strip()
        if stripped.startswith("- path:") or stripped.startswith("path:"):
            found.append(stripped.split("path:", 1)[1].strip())
    return found


def ledger_path(root, change_id):
    return root / "changes" / change_id / "change.yml"


def load(root, change_id):
    path = ledger_path(root, change_id)
    if not path.exists():
        die("no ledger at " + str(path))
    led = parse(path.read_text(), str(path))
    if led["id"] != change_id:
        die("ledger id is " + led["id"] + ", not " + change_id)
    return led


def check_status(value):
    if value not in STATUSES:
        die("bad status: " + value)


def check_ledger(led, root):
    if led["version"] != "1":
        die("version must be 1")
    if not led["id"] or not led["title"]:
        die("id and title are required")
    if led["kind"] not in KINDS:
        die("bad kind: " + led["kind"])
    check_status(led["status"])
    if led["pr_policy"] and led["pr_policy"] not in POLICIES:
        die("bad pr_policy: " + led["pr_policy"])
    member_paths = members_of(root)
    seen = set()
    for sl in led["slices"]:
        if not sl["id"] or sl["id"] in seen:
            die("duplicate or empty slice id")
        seen.add(sl["id"])
        check_status(sl["status"])
        if member_paths is None and sl.get("repo"):
            die("single project slices omit repo")
        if member_paths is not None:
            if sl.get("repo") not in member_paths:
                die("slice repo is not a workspace member: " + sl.get("repo", ""))
        task_ids = set()
        for task in sl["tasks"]:
            if not task["id"] or task["id"] in task_ids:
                die("duplicate or empty task id")
            task_ids.add(task["id"])
            if not task["title"] or not task["path"]:
                die("task title and path are required")
            check_status(task["status"])


def save(root, led):
    check_ledger(led, root)
    path = ledger_path(root, led["id"])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(dump(led))
    member_paths = members_of(root)
    if member_paths is None:
        return
    for member in member_paths:
        subset = [sl for sl in led["slices"] if sl.get("repo") == member]
        dest = root / member / "changes" / led["id"] / "change.yml"
        if not subset and not dest.exists():
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        copy = dict(led)
        copy["slices"] = subset
        dest.write_text(dump(copy))


def require_slice(led, slice_id):
    for sl in led["slices"]:
        if sl["id"] == slice_id:
            return sl
    die("no slice: " + slice_id)


def main():
    parser = argparse.ArgumentParser(prog="changes.sh")
    parser.add_argument("--root", default="")
    sub = parser.add_subparsers(dest="cmd", required=True)

    init = sub.add_parser("init")
    init.add_argument("--id", required=True)
    init.add_argument("--title", required=True)
    init.add_argument("--kind", required=True)
    init.add_argument("--status", default="proposed")

    meta = sub.add_parser("meta")
    meta.add_argument("--id", required=True)
    meta.add_argument("--status")
    meta.add_argument("--pr-policy")
    meta.add_argument("--title")

    add_slice = sub.add_parser("add-slice")
    add_slice.add_argument("--id", required=True)
    add_slice.add_argument("--slice", required=True)
    add_slice.add_argument("--repo")
    add_slice.add_argument("--status", default="proposed")
    add_slice.add_argument("--interface", action="append", default=[])

    set_slice = sub.add_parser("set-slice")
    set_slice.add_argument("--id", required=True)
    set_slice.add_argument("--slice", required=True)
    set_slice.add_argument("--status", required=True)

    add_task = sub.add_parser("add-task")
    add_task.add_argument("--id", required=True)
    add_task.add_argument("--slice", required=True)
    add_task.add_argument("--task", required=True)
    add_task.add_argument("--title", required=True)
    add_task.add_argument("--path", required=True)
    add_task.add_argument("--status", default="proposed")

    set_task = sub.add_parser("set-task")
    set_task.add_argument("--id", required=True)
    set_task.add_argument("--slice", required=True)
    set_task.add_argument("--task", required=True)
    set_task.add_argument("--status", required=True)

    validate = sub.add_parser("validate")
    validate.add_argument("--id", required=True)

    args = parser.parse_args()
    root = Path(args.root).resolve() if args.root else find_root(Path.cwd())

    if args.cmd == "init":
        if args.kind not in KINDS:
            die("bad kind: " + args.kind)
        check_status(args.status)
        path = ledger_path(root, args.id)
        if path.exists():
            die("ledger already exists: " + str(path))
        led = blank()
        led.update(id=args.id, title=args.title, kind=args.kind, status=args.status)
        save(root, led)
        return

    led = load(root, args.id)
    if args.cmd == "validate":
        check_ledger(led, root)
        return
    if args.cmd == "meta":
        if args.status:
            check_status(args.status)
            led["status"] = args.status
        if args.pr_policy:
            if args.pr_policy not in POLICIES:
                die("bad pr_policy: " + args.pr_policy)
            led["pr_policy"] = args.pr_policy
        if args.title:
            led["title"] = args.title
    elif args.cmd == "add-slice":
        check_status(args.status)
        if any(sl["id"] == args.slice for sl in led["slices"]):
            die("slice exists: " + args.slice)
        member_paths = members_of(root)
        if member_paths is None and args.repo:
            die("single project slices omit repo")
        if member_paths is not None and args.repo not in member_paths:
            die("slice repo is not a workspace member: " + (args.repo or ""))
        sl = {
            "id": args.slice,
            "status": args.status,
            "interfaces": list(args.interface),
            "tasks": [],
        }
        if args.repo:
            sl["repo"] = args.repo
        led["slices"].append(sl)
    elif args.cmd == "set-slice":
        check_status(args.status)
        require_slice(led, args.slice)["status"] = args.status
    elif args.cmd == "add-task":
        check_status(args.status)
        sl = require_slice(led, args.slice)
        if any(task["id"] == args.task for task in sl["tasks"]):
            die("task exists: " + args.task)
        sl["tasks"].append(
            {
                "id": args.task,
                "title": args.title,
                "status": args.status,
                "path": args.path,
            }
        )
    elif args.cmd == "set-task":
        check_status(args.status)
        sl = require_slice(led, args.slice)
        for task in sl["tasks"]:
            if task["id"] == args.task:
                task["status"] = args.status
                break
        else:
            die("no task: " + args.task)
    save(root, led)


if __name__ == "__main__":
    main()
PY
