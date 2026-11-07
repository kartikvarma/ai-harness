# changes.yml schema

Shared work record. Commit it. `scripts/changes.sh` is the only writer of `changes.yml`, and only after the design gate. The file starts with `# changes.sh`. Hand-written YAML fails `validate`.

## Locations

- **Single project:** `<repo>/changes/changes.yml` plus `changes/<id>/*.md`
- **Workspace parent:** the full ledger (every slice)
- **Member repo:** only slices whose `repo` matches that member. Same `id`.

## File

```yaml
version: 1
id: add-billing
title: Add billing
kind: feature
status: in_progress
pr_policy: one_slice_one_pr
slices:
  - id: api-invoices
    repo: api
    status: in_progress
    interfaces: [InvoiceService]
    tasks:
      - id: t1
        title: Invoice API contract + tests
        status: done
        path: changes/add-billing/t1-invoice-api.md
```

| Field | Values |
|---|---|
| `kind` | `feature` \| `bug` \| `new-repo` |
| `status` / slice `status` / task `status` | `proposed` \| `in_progress` \| `review` \| `done` \| `blocked` |
| `pr_policy` | `one_slice_one_pr` \| `batched` |
| `slices[].repo` | Member `path` from `workspace.yml`. **Omit** in a single project. |
| `slices[].interfaces` | Names of the contracts this slice owns |
| `tasks[].path` | Repo-relative path to the task markdown |

## Change folder

`changes/<id>/` (same `id` as the yaml):

| File | When |
|---|---|
| `design.md` | Design gate passed |
| `plan.md` | Slice/PR-policy gate passed |
| `tN-<slug>.md` | One file per task |

Task markdown: title, acceptance criteria, interfaces, test plan, status, optional Decisions table. Start from `templates/task.md`.

Decision rows live in that task file. They are not fields of changes.yml. `scripts/decisions.sh validate` checks the table. `scripts/changes.sh` still writes status only.
